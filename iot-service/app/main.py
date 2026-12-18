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

    scheduler.start()

    yield

    if scheduler.running:
        scheduler.shutdown(wait=False)


app = FastAPI(
    title="KKN Tematik RESIK - IoT Service",
    description="ThingSpeak polling service for Task 3.02",
    version="0.3.0",
    lifespan=lifespan,
)


@app.get("/")
async def root():
    return {
        "service": "RESIK IoT Service",
        "version": app.version,
        "database": "disabled - development mode",
    }


@app.get("/health")
async def health():
    return {
        "status": "healthy",
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "nodes": node_status,
    }


@app.get("/telemetry/latest")
async def latest_telemetry():
    return {
        "total": len(telemetry_records),
        "storage": "in-memory (temporary; resets on restart)",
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
