
from datetime import datetime

from pydantic import BaseModel, Field


# Data monitoring kapasitas sampah organik
class TelemetryReading(BaseModel):
    device_id: str
    external_entry_id: int
    weight_kg: float = Field(ge=0)
    distance_cm: float | None = Field(default=None, ge=0)
    fill_percentage: float | None = Field(default=None, ge=0, le=100)
    status: str
    recorded_at: datetime


# Data monitoring suhu dan kelembapan pengomposan
class CompostReading(BaseModel):
    device_id: str
    external_entry_id: int
    temperature: float | None = None
    soil_adc: float | None = None
    humidity: float | None = None
    recorded_at: datetime


# Data timbangan bank sampah
class ScaleReading(BaseModel):
    device_id: str
    external_entry_id: int
    waste_type: str
    weight_kg: float = Field(ge=0)
    recorded_at: datetime
