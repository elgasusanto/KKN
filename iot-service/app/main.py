import logging
import os
from contextlib import asynccontextmanager
from datetime import datetime, timezone
from logging.handlers import RotatingFileHandler

from apscheduler.schedulers.asyncio import AsyncIOScheduler
from fastapi import FastAPI

from app.config import CHANNELS
from app.processor import (
    node_status,
    sync_channel,
    sync_thingspeak,
    telemetry_records,
    compost_records,
    scale_records,
)

# --- [3.02] Logging: tampil di konsol DAN tersimpan di logs/iot-service.log ---
os.makedirs("logs", exist_ok=True)
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)-7s | %(name)s | %(message)s",
    handlers=[
        logging.StreamHandler(),
        RotatingFileHandler(
            "logs/iot-service.log", maxBytes=1_000_000, backupCount=3, encoding="utf-8"
        ),
    ],
)
# httpx mencatat URL lengkap (termasuk api_key) pada level INFO -> bungkam agar
# Read API Key tidak bocor ke file log.
logging.getLogger("httpx").setLevel(logging.WARNING)
logging.getLogger("httpcore").setLevel(logging.WARNING)

scheduler = AsyncIOScheduler(timezone="Asia/Jakarta")


@asynccontextmanager
async def lifespan(app: FastAPI):
    for channel in CHANNELS:
        scheduler.add_job(
            sync_channel,
            trigger="interval",
            seconds=channel.polling_interval,
            args=[channel],
            id=f"thingspeak_sync_{channel.device_id}",
            max_instances=1,
            coalesce=True,
            replace_existing=True,
        )

    # Ambil data sekali saat service mulai agar status node tidak menunggu interval pertama.
    await sync_thingspeak()
    scheduler.start()

    yield

    if scheduler.running:
        scheduler.shutdown(wait=False)


app = FastAPI(
    title="KKN Tematik RESIK - IoT Service",
    description="ThingSpeak polling service for Task 3.02",
    version="0.4.0",
    lifespan=lifespan,
)


def get_device_data_health(channel, now: datetime | None = None) -> dict:
    """Menilai aktivitas perangkat dari waktu feed, bukan waktu polling."""
    state = node_status[channel.device_id]
    last_data_at = state.get("last_data_at")

    if not last_data_at:
        return {
            "status": "INACTIVE",
            "last_data_at": None,
            "data_age_seconds": None,
            "stale_after_seconds": channel.polling_interval * 2,
        }

    try:
        recorded_at = datetime.fromisoformat(last_data_at)
        current_time = now or datetime.now().astimezone()
        age_seconds = max(0, (current_time - recorded_at).total_seconds())
    except (TypeError, ValueError):
        return {
            "status": "INACTIVE",
            "last_data_at": last_data_at,
            "data_age_seconds": None,
            "stale_after_seconds": channel.polling_interval * 2,
        }

    stale_after = channel.polling_interval * 2
    return {
        "status": "ACTIVE" if age_seconds <= stale_after else "INACTIVE",
        "last_data_at": last_data_at,
        "data_age_seconds": round(age_seconds),
        "stale_after_seconds": stale_after,
    }


@app.get("/")
async def root():
    return {
        "service": "RESIK IoT Service",
        "version": app.version,
        "database": "disabled - development mode",
    }


@app.get("/health")
async def health():
    """Ringkasan kondisi service, database, dan koneksi setiap channel."""
    configured_nodes = {}
    for channel in CHANNELS:
        state = node_status[channel.device_id]
        data_health = get_device_data_health(channel)
        configured_nodes[channel.device_id] = {
            "channel_id": channel.channel_id,
            "connection": state["status"],
            "last_sync": state["last_sync"],
            "last_data_at": data_health["last_data_at"],
            "data_status": data_health["status"],
            "data_age_seconds": data_health["data_age_seconds"],
            "stale_after_seconds": data_health["stale_after_seconds"],
            "error": state["error"],
            # [3.02] Riwayat koneksi per node (isolasi error jaringan)
            "last_success": state.get("last_success"),
            "last_error_at": state.get("last_error_at"),
            "consecutive_failures": state.get("consecutive_failures", 0),
            "polling_interval_seconds": channel.polling_interval,
            "read_api_key_configured": bool(channel.read_api_key),
        }

    connected = all(
        item["connection"] == "CONNECTED"
        for item in configured_nodes.values()
    )
    return {
        "status": "healthy" if connected else "degraded",
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "database": {
            "status": "not_configured",
            "type": None,
            "message": "Jenis database belum dikonfirmasi; data sementara disimpan di memory.",
        },
        "thingspeak": {
            "status": "connected" if connected else "degraded",
            "nodes": configured_nodes,
        },
    }


@app.get("/telemetry/latest")
async def latest_telemetry():
    """Data telemetry terbaru beserta status aktif seluruh node."""
    nodes = {}
    for channel in CHANNELS:
        state = node_status[channel.device_id]
        data_health = get_device_data_health(channel)
        nodes[channel.device_id] = {
            **data_health,
            "connection": state["status"],
            "last_sync": state["last_sync"],
            "channel_id": channel.channel_id,
        }

    return {
        "total": len(telemetry_records),
        "storage": "in-memory (temporary; resets on restart)",
        "nodes": nodes,
        "data": telemetry_records,
    }


@app.get("/compost/latest")
async def latest_compost():
    return {
        "total": len(compost_records),
        "storage": "in-memory (temporary; resets on restart)",
        "data": compost_records,
    }


@app.get("/scale/latest")
async def latest_scale():
    return {
        "total": len(scale_records),
        "storage": "in-memory (temporary; resets on restart)",
        "data": scale_records,
    }


@app.post("/sync/thingspeak")
async def manual_sync():
    return await sync_thingspeak()
