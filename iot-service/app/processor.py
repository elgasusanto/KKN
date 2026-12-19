
import asyncio
import logging
from datetime import datetime

import httpx

from app.config import CHANNELS, HTTP_TIMEOUT, MAX_MEMORY_RECORDS
from app.sanitizer import (
    sanitize_reading,
    sanitize_compost,
    sanitize_scale,
)
from app.thingspeak_worker import fetch_all_channels, fetch_channel

logger = logging.getLogger(__name__)

telemetry_records: list[dict] = []
compost_records: list[dict] = []
scale_records: list[dict] = []

processed_entries: set[tuple[str, int]] = set()

# Mencegah Scheduler dan Manual Sync mengubah data memori bersamaan.
# [3.02] Lock HANYA dipegang saat memproses hasil (process_results), BUKAN
# saat menunggu ThingSpeak. Jika tidak, retry/timeout satu node akan
# membuat node lain ikut antre menunggu lock.
sync_lock = asyncio.Lock()


def _new_node_state() -> dict:
    return {
        "status": "NOT_SYNCED",
        "last_sync": None,
        "last_success": None,          # [3.02]
        "last_error_at": None,         # [3.02]
        "consecutive_failures": 0,     # [3.02]
        "last_data_at": None,
        "error": None,
    }


node_status = {f"NODE_0{i}": _new_node_state() for i in range(1, 5)}


def process_results(results: list[dict]) -> dict:
    inserted = 0
    invalid = 0

    for result in results:
        device_id = result["device_id"]
        # [3.02] setdefault: device_id tak dikenal tidak boleh membuat KeyError
        # yang menggagalkan pemrosesan node lain.
        state = node_status.setdefault(device_id, _new_node_state())

        now = datetime.now().astimezone().isoformat()
        state["last_sync"] = now

        if not result["success"]:
            state["status"] = "ERROR"
            state["error"] = result["error"]
            state["last_error_at"] = now
            state["consecutive_failures"] += 1
            continue

        if state["status"] == "ERROR":
            logger.info(
                "[%s] pulih setelah %d kegagalan beruntun",
                device_id,
                state["consecutive_failures"],
            )
        state["status"] = "CONNECTED"
        state["error"] = None
        state["last_success"] = now
        state["consecutive_failures"] = 0

        for feed in result["feeds"]:
            try:
                entry_id = int(feed["entry_id"])
                key = (device_id, entry_id)

                # Sanitasi dilakukan sebelum deduplikasi agar timestamp data
                # terakhir tetap bisa diperbarui saat feed yang sama dipolling ulang.
                if device_id in ("NODE_01", "NODE_03"):
                    reading = sanitize_reading(device_id, feed)
                    target_records = telemetry_records
                elif device_id == "NODE_02":
                    reading = sanitize_compost(device_id, feed)
                    target_records = compost_records
                elif device_id == "NODE_04":
                    reading = sanitize_scale(device_id, feed)
                    target_records = scale_records
                else:
                    continue

                recorded_at = reading.recorded_at
                previous_data_at = state.get("last_data_at")
                if previous_data_at is None:
                    state["last_data_at"] = recorded_at.isoformat()
                else:
                    previous_dt = datetime.fromisoformat(previous_data_at)
                    if recorded_at > previous_dt:
                        state["last_data_at"] = recorded_at.isoformat()

                if key in processed_entries:
                    continue

                target_records.append(reading.model_dump(mode="json"))
                processed_entries.add(key)
                inserted += 1

            except (KeyError, TypeError, ValueError) as exc:
                invalid += 1
                logger.warning(
                    "Skipping invalid feed from %s: %s",
                    device_id,
                    exc,
                )

    for records in (
        telemetry_records,
        compost_records,
        scale_records,
    ):
        if len(records) > MAX_MEMORY_RECORDS:
            del records[:-MAX_MEMORY_RECORDS]

    return {
        "message": "ThingSpeak synchronization completed",
        "inserted": inserted,
        "invalid": invalid,
        "total_records_in_memory": (
            len(telemetry_records)
            + len(compost_records)
            + len(scale_records)
        ),
        "data": {
            "organic": telemetry_records,
            "compost": compost_records,
            "scale": scale_records,
        },
        "nodes": node_status,
    }


async def sync_channel(channel) -> dict:
    device_id = getattr(channel, "device_id", "unknown")

    # [3.02] Fetch (termasuk retry) berjalan TANPA lock dan terisolasi per node.
    try:
        async with httpx.AsyncClient(timeout=HTTP_TIMEOUT) as client:
            result = await fetch_channel(client, channel)
    except Exception as exc:  # jaring pengaman: job scheduler tidak boleh mati
        logger.exception("[%s] sync gagal tak terduga", device_id)
        result = {
            "device_id": device_id,
            "channel_id": getattr(channel, "channel_id", None),
            "success": False,
            "error": f"Unhandled sync error: {type(exc).__name__}: {exc}",
            "feeds": [],
        }

    # Lock hanya untuk bagian singkat yang mengubah data bersama.
    async with sync_lock:
        return process_results([result])


async def sync_thingspeak() -> dict:
    # Manual Sync: tarik semua channel dulu (tanpa lock), baru proses di bawah lock.
    results = await fetch_all_channels()
    async with sync_lock:
        return process_results(results)
