import pytest
from app import processor
from app.sanitizer import sanitize_reading

def sample_feed(**overrides):
    feed = {
        "entry_id": 1,
        "field1": "2.5",
        "field2": "30",
        "field3": "45",
        "field4": "KOSONG",
        "created_at": "2026-12-16T10:00:00Z",
    }
    feed.update(overrides)
    return feed

def test_normal_reading_converts_timestamp_to_wib():
    result = sanitize_reading("NODE_01", sample_feed())
    assert result.weight_kg == 2.5
    assert result.distance_cm == 30
    assert result.fill_percentage == 45
    assert result.status == "KOSONG"
    assert result.recorded_at.hour == 17
    assert result.recorded_at.utcoffset().total_seconds() == 25200

def test_negative_weight_becomes_zero():
    result = sanitize_reading("NODE_01", sample_feed(field1="-0.19"))
    assert result.weight_kg == 0.0

def test_error_sensor_values_become_null_and_gangguan():
    result = sanitize_reading("NODE_01", sample_feed(field2="ERROR", field3="ERROR"))
    assert result.distance_cm is None
    assert result.fill_percentage is None
    assert result.status == "GANGGUAN"

def test_invalid_fill_percentage_becomes_null():
    result = sanitize_reading("NODE_01", sample_feed(field3="120"))
    assert result.fill_percentage is None
    assert result.status == "GANGGUAN"

def test_missing_entry_id_is_rejected():
    with pytest.raises(ValueError, match="entry_id"):
        sanitize_reading("NODE_01", sample_feed(entry_id=None))


def test_duplicate_entry_id_is_saved_once(monkeypatch):
    monkeypatch.setattr(processor, "telemetry_records", [])
    monkeypatch.setattr(processor, "processed_entries", set())
    monkeypatch.setattr(processor, "node_status", {})

    result = processor.process_results([{
        "device_id": "NODE_01",
        "success": True,
        "feeds": [sample_feed(), sample_feed()],
    }])

    assert result["inserted"] == 1
    assert len(processor.telemetry_records) == 1

@pytest.mark.parametrize(
    "code, expected",
    [("0", "KOSONG"), ("1", "HAMPIR PENUH"), ("2", "PENUH")],
)
def test_status_code_is_translated(code, expected):
    result = sanitize_reading("NODE_01", sample_feed(field4=code))
    assert result.status == expected