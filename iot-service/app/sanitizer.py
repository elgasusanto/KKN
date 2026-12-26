from datetime import datetime, timezone
from zoneinfo import ZoneInfo

from app.schemas import (
    TelemetryReading,
    CompostReading,
    ScaleReading,
    clean_number,
)

WIB = ZoneInfo("Asia/Jakarta")

# Kode field4 dari sensor. Disimpulkan dari data ThingSpeak NODE_01 & NODE_03
# (isi 0-43% = 0, 50-68% = 1, 88-100% = 2), belum dikonfirmasi tim Elektro.
STATUS_CODES = {"0": "KOSONG", "1": "HAMPIR PENUH", "2": "PENUH"}


def clean_timestamp(feed: dict):
    raw_timestamp = feed.get("created_at")

    if raw_timestamp:
        try:
            timestamp = datetime.fromisoformat(
                str(raw_timestamp).replace("Z", "+00:00")
            )
        except ValueError as exc:
            raise ValueError(
                "Invalid ThingSpeak created_at timestamp"
            ) from exc

        if timestamp.tzinfo is None:
            timestamp = timestamp.replace(tzinfo=timezone.utc)

        return timestamp.astimezone(WIB)

    return datetime.now(WIB)


def get_entry_id(feed: dict) -> int:
    entry_id = feed.get("entry_id")

    if entry_id is None:
        raise ValueError("ThingSpeak feed is missing entry_id")

    try:
        return int(entry_id)
    except (ValueError, TypeError):
        raise ValueError(
            "ThingSpeak entry_id must be an integer"
        )


# NODE_01 dan NODE_03: Monitoring kapasitas sampah organik
def sanitize_reading(device_id: str, feed: dict) -> TelemetryReading:
    entry_id = get_entry_id(feed)

    distance = clean_number(feed.get("field2"))
    fill = clean_number(feed.get("field3"))

    if distance is not None and distance < 0:
        distance = None

    if fill is not None and not 0 <= fill <= 100:
        fill = None

    raw_status = str(feed.get("field4") or "KOSONG").strip()

    sensor_error = distance is None or fill is None

    status = (
        "GANGGUAN"
        if sensor_error
        else STATUS_CODES.get(raw_status, raw_status)
    )

    return TelemetryReading(
        device_id=device_id,
        external_entry_id=entry_id,
        weight_kg=feed.get("field1"),  # dinormalisasi oleh schema
        distance_cm=distance,
        fill_percentage=fill,
        status=status,
        recorded_at=clean_timestamp(feed),
    )


# NODE_02: Monitoring pengomposan
def sanitize_compost(device_id: str, feed: dict) -> CompostReading:
    return CompostReading(
        device_id=device_id,
        external_entry_id=get_entry_id(feed),
        temperature=clean_number(feed.get("field1")),
        soil_adc=clean_number(feed.get("field2")),
        humidity=clean_number(feed.get("field3")),
        recorded_at=clean_timestamp(feed),
    )


# NODE_04: Timbangan bank sampah
def sanitize_scale(device_id: str, feed: dict) -> ScaleReading:
    waste_type = str(feed.get("field1") or "").strip()

    if not waste_type:
        raise ValueError("Waste type is missing")

    weight = clean_number(feed.get("field2"))

    if weight is None or weight < 0:
        raise ValueError("Invalid scale weight")

    return ScaleReading(
        device_id=device_id,
        external_entry_id=get_entry_id(feed),
        waste_type=waste_type,
        weight_kg=weight,
        recorded_at=clean_timestamp(feed),
    )