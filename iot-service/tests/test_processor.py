import pytest
from app import processor

@pytest.mark.asyncio
async def test_sync_deduplicates_same_device_entry(monkeypatch):
    processor.telemetry_records.clear()
    processor.processed_entries.clear()

    payload = [{
        "device_id": "NODE_01",
        "success": True,
        "error": None,
        "feeds": [
            {"entry_id": 77, "field1": "1", "field2": "20", "field3": "50",
             "field4": "KOSONG", "created_at": "2026-12-16T10:00:00Z"},
            {"entry_id": 77, "field1": "1", "field2": "20", "field3": "50",
             "field4": "KOSONG", "created_at": "2026-12-16T10:00:00Z"},
        ],
    }, {
        "device_id": "NODE_02", "success": False, "error": "test failure", "feeds": []
    }, {
        "device_id": "NODE_03", "success": False, "error": "test failure", "feeds": []
    }]

    async def fake_fetch():
        return payload

    monkeypatch.setattr(processor, "fetch_all_channels", fake_fetch)
    result = await processor.sync_thingspeak()

    assert result["inserted"] == 1
    assert result["total_records_in_memory"] == 1
    assert processor.node_status["NODE_01"]["status"] == "CONNECTED"
    assert processor.node_status["NODE_02"]["status"] == "ERROR"
