from datetime import datetime
from typing import Annotated

from pydantic import (
    BaseModel,
    BeforeValidator,
    Field,
)

# Diselaraskan dengan Laravel: StoreOrganicReadingRequest dan config/iot.php
DEVICE_ID_PATTERN = r"^NODE_\d{2}$"
HARD_MAX_WEIGHT_KG = 500


def clean_number(value):
    """Ubah input sensor menjadi float; None jika kosong/non-numerik."""
    try:
        number = float(str(value).strip())
    except ValueError:
        return None

    if number != number or number in (float("inf"), float("-inf")):
        return None

    return number


def normalize_weight(value) -> float:
    """Berat negatif/non-numerik menjadi 0.0, lalu dibulatkan 2 desimal."""
    number = clean_number(value)

    if number is None:
        return 0.0

    # Pembulatan sama seperti OrganicReadingProcessor di Laravel
    return round(max(0.0, number), 2)


DeviceId = Annotated[str, Field(pattern=DEVICE_ID_PATTERN)]
EntryId = Annotated[int, Field(ge=1)]
SensorWeight = Annotated[
    float,
    BeforeValidator(normalize_weight),
    Field(ge=0, le=HARD_MAX_WEIGHT_KG),
]


class ReadingBase(BaseModel):
    device_id: DeviceId
    external_entry_id: EntryId
    recorded_at: datetime


# Data monitoring kapasitas sampah organik
class TelemetryReading(ReadingBase):
    weight_kg: SensorWeight
    distance_cm: float | None = Field(default=None, ge=0)
    fill_percentage: float | None = Field(default=None, ge=0, le=100)
    status: str


# Data monitoring suhu dan kelembapan pengomposan
class CompostReading(ReadingBase):
    temperature: float | None = None
    soil_adc: float | None = None
    humidity: float | None = None


# Data timbangan bank sampah
class ScaleReading(ReadingBase):
    waste_type: str
    weight_kg: float = Field(ge=0, le=HARD_MAX_WEIGHT_KG)