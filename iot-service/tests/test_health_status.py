from datetime import datetime, timedelta
from types import SimpleNamespace

from app.main import get_device_data_health
from app.processor import node_status


def test_device_is_active_when_latest_feed_is_fresh():
    channel = SimpleNamespace(device_id="NODE_01", polling_interval=30)
    now = datetime.now().astimezone()
    node_status["NODE_01"]["last_data_at"] = (now - timedelta(seconds=20)).isoformat()

    result = get_device_data_health(channel, now)

    assert result["status"] == "ACTIVE"
    assert result["data_age_seconds"] == 20
    assert result["stale_after_seconds"] == 60


def test_device_is_inactive_when_latest_feed_is_stale():
    channel = SimpleNamespace(device_id="NODE_02", polling_interval=300)
    now = datetime.now().astimezone()
    node_status["NODE_02"]["last_data_at"] = (now - timedelta(seconds=700)).isoformat()

    result = get_device_data_health(channel, now)

    assert result["status"] == "INACTIVE"
    assert result["data_age_seconds"] == 700
    assert result["stale_after_seconds"] == 600


def test_device_without_any_feed_is_inactive():
    channel = SimpleNamespace(device_id="NODE_03", polling_interval=30)
    node_status["NODE_03"]["last_data_at"] = None

    result = get_device_data_health(channel)

    assert result["status"] == "INACTIVE"
    assert result["last_data_at"] is None
    assert result["data_age_seconds"] is None
