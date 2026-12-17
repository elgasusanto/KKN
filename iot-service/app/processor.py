import logging
from datetime import datetime
from app.config import MAX_MEMORY_RECORDS
from app.sanitizer import sanitize_reading
from app.thingspeak_worker import fetch_all_channels

logger = logging.getLogger(__name__)

# Temporary process-memory store for development only.
# It is cleared when the service restarts and is NOT permanent database storage.
telemetry_records: list[dict] = []
processed_entries: set[tuple[str, int]] = set()

node_status = {
    "NODE_01": {"status": "NOT_SYNCED", "last_sync": None, "error": None},
    "NODE_02": {"status": "NOT_SYNCED", "last_sync": None, "error": None},
    "NODE_03": {"status": "NOT_SYNCED", "last_sync": None, "error": None},
}

async def sync_thingspeak() -> dict:
    results = await fetch_all_channels()
    inserted = 0
    invalid = 0

    for result in results:
        device_id = result["device_id"]
        state = node_status[device_id]
        state["last_sync"] = datetime.now().astimezone().isoformat()

        if not result["success"]:
            state["status"] = "ERROR"
            state["error"] = result["error"]
            continue

        state["status"] = "CONNECTED"
        state["error"] = None

        for feed in result["feeds"]:
            try:
                entry_id = int(feed["entry_id"])
                key = (device_id, entry_id)
                if key in processed_entries:
                    continue

                reading = sanitize_reading(device_id, feed)
                telemetry_records.append(reading.model_dump(mode="json"))
                processed_entries.add(key)
                inserted += 1
            except (KeyError, TypeError, ValueError) as exc:
                invalid += 1
                logger.warning("Skipping invalid feed from %s: %s", device_id, exc)

    # Bound development memory usage. Keep dedup keys for the current process
    # so older entries aren't re-added on the next poll.
    if len(telemetry_records) > MAX_MEMORY_RECORDS:
        del telemetry_records[:-MAX_MEMORY_RECORDS]

    return {
        "message": "ThingSpeak synchronization completed",
        "inserted": inserted,
        "invalid": invalid,
        "total_records_in_memory": len(telemetry_records),
        "nodes": node_status,
    }
