from datetime import datetime
from pydantic import BaseModel, Field

class TelemetryReading(BaseModel):
    device_id: str
    external_entry_id: int
    weight_kg: float = Field(ge=0)
    distance_cm: float | None = Field(default=None, ge=0)
    fill_percentage: float | None = Field(default=None, ge=0, le=100)
    status: str
    recorded_at: datetime
