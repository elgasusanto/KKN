
import os
from dataclasses import dataclass
from dotenv import load_dotenv

load_dotenv()


@dataclass(frozen=True)
class ChannelConfig:
    device_id: str
    channel_id: str
    read_api_key: str
    polling_interval: int


def _channel(
    device_id: str,
    number: int,
    default_id: str,
    polling_interval: int,
) -> ChannelConfig:
    return ChannelConfig(
        device_id=device_id,
        channel_id=os.getenv(
            f"THINGSPEAK_CHANNEL_{number}", default_id
        ).strip(),
        read_api_key=os.getenv(
            f"THINGSPEAK_KEY_{number}", ""
        ).strip(),
        polling_interval=polling_interval,
    )


CHANNELS = (
    _channel("NODE_01", 1, "3620156", 30),
    _channel("NODE_02", 2, "3618247", 300),
    _channel("NODE_03", 3, "3620683", 30),
    _channel("NODE_04", 4, "3619489", 60),
)

THINGSPEAK_RESULTS = max(
    1, int(os.getenv("THINGSPEAK_RESULTS", "1"))
)

HTTP_TIMEOUT = float(os.getenv("THINGSPEAK_TIMEOUT", "10"))

MAX_MEMORY_RECORDS = max(
    1, int(os.getenv("MAX_MEMORY_RECORDS", "500"))
)
