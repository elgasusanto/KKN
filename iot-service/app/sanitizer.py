from datetime import datetime, timezone
from zoneinfo import ZoneInfo

from app.schemas import TelemetryReading

WIB = ZoneInfo("Asia/Jakarta")

def clean_number(value):
    if value is None or str(value).strip().upper() in {"", "ERROR", "NAN", "NONE"}:
        return None
    try:
        number = float(value)
    except (ValueError, TypeError):
        return None
    if number != number or number in (float("inf"), float("-inf")):
        return None
    return number

def sanitize_reading(device_id: str, feed: dict) -> TelemetryReading:
    entry_id = feed.get("entry_id")
    if entry_id is None:
        raise ValueError("ThingSpeak feed is missing entry_id")

    try:
        external_entry_id = int(entry_id)
    except (ValueError, TypeError):
        raise ValueError("ThingSpeak entry_id must be an integer")

    weight = clean_number(feed.get("field1"))
    distance = clean_number(feed.get("field2"))
    fill = clean_number(feed.get("field3"))

    # Per project rules: negative/invalid weight is normalized to zero.
    if weight is None or weight < 0:
        weight = 0.0

    # Invalid sensor values become null. A broken distance/fill sensor
    # automatically marks the reading as GANGGUAN.
    if distance is not None and distance < 0:
        distance = None
    if fill is not None and not 0 <= fill <= 100:
        fill = None

    sensor_error = distance is None or fill is None
    status = "GANGGUAN" if sensor_error else (str(feed.get("field4") or "KOSONG").strip())

    raw_timestamp = feed.get("created_at")
    if raw_timestamp:
        try:
            timestamp = datetime.fromisoformat(str(raw_timestamp).replace("Z", "+00:00"))
        except ValueError as exc:
            raise ValueError("Invalid ThingSpeak created_at timestamp") from exc
        if timestamp.tzinfo is None:
            timestamp = timestamp.replace(tzinfo=timezone.utc)
        recorded_at = timestamp.astimezone(WIB)
    else:
        recorded_at = datetime.now(WIB)

    return TelemetryReading(
        device_id=device_id,
        external_entry_id=external_entry_id,
        weight_kg=weight,
        distance_cm=distance,
        fill_percentage=fill,
        status=status,
        recorded_at=recorded_at,
    )
