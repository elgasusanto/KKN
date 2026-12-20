import asyncio
from datetime import datetime
from types import SimpleNamespace

import pytest

from app import processor as p


class FakeReading:
    def __init__(self, data):
        self._d = data
        self.recorded_at = datetime.now().astimezone()

    def model_dump(self, mode="json"):
        return self._d

def ok_result(device_id, entry_id=1):
    return {"device_id": device_id, "channel_id": "1", "success": True,
            "error": None, "feeds": [{"entry_id": entry_id}]}


def bad_result(device_id, msg="ThingSpeak returned HTTP 500"):
    return {"device_id": device_id, "channel_id": "1", "success": False,
            "error": msg, "feeds": []}


@pytest.fixture(autouse=True)
def _reset(monkeypatch):
    for r in (p.telemetry_records, p.compost_records, p.scale_records):
        r.clear()
    p.processed_entries.clear()
    for k in list(p.node_status):
        p.node_status[k] = p._new_node_state()
    monkeypatch.setattr(p, "sanitize_reading", lambda d, f: FakeReading({"d": d, **f}))
    monkeypatch.setattr(p, "sanitize_compost", lambda d, f: FakeReading({"d": d, **f}))


def test_gagal_menaikkan_counter_dan_sukses_mereset():
    p.process_results([bad_result("NODE_02")])
    p.process_results([bad_result("NODE_02")])
    st = p.node_status["NODE_02"]
    assert st["status"] == "ERROR" and st["consecutive_failures"] == 2
    assert st["last_error_at"] is not None

    p.process_results([ok_result("NODE_02")])
    st = p.node_status["NODE_02"]
    assert st["status"] == "CONNECTED" and st["consecutive_failures"] == 0
    assert st["error"] is None and st["last_success"] is not None


def test_node_gagal_tidak_menghalangi_data_node_lain():
    out = p.process_results([ok_result("NODE_01"), bad_result("NODE_02"), ok_result("NODE_03", 5)])
    assert out["inserted"] == 2
    assert p.node_status["NODE_01"]["status"] == "CONNECTED"
    assert p.node_status["NODE_02"]["status"] == "ERROR"
    assert p.node_status["NODE_03"]["status"] == "CONNECTED"


def test_device_id_tak_dikenal_tidak_membuat_keyerror():
    out = p.process_results([bad_result("NODE_99"), ok_result("NODE_01")])
    assert "NODE_99" in p.node_status
    assert out["inserted"] == 1


def test_dedup_tetap_berfungsi():
    p.process_results([ok_result("NODE_01", 7)])
    out = p.process_results([ok_result("NODE_01", 7)])
    assert out["inserted"] == 0 and len(p.telemetry_records) == 1


def test_node_lambat_tidak_membuat_node_lain_antre(monkeypatch):
    """Retry/timeout NODE_02 tidak boleh menahan NODE_01 (lock tidak dipegang saat fetch)."""
    finished = []

    async def fake_fetch(client, channel):
        if channel.device_id == "NODE_02":
            await asyncio.sleep(0.3)          # node bermasalah, lama
            return bad_result("NODE_02")
        return ok_result(channel.device_id)

    monkeypatch.setattr(p, "fetch_channel", fake_fetch)

    async def run_one(ch):
        await p.sync_channel(ch)
        finished.append(ch.device_id)

    async def go():
        n1 = SimpleNamespace(device_id="NODE_01", channel_id="1")
        n2 = SimpleNamespace(device_id="NODE_02", channel_id="2")
        await asyncio.gather(run_one(n2), run_one(n1))

    asyncio.run(go())
    assert finished == ["NODE_01", "NODE_02"]   # NODE_01 selesai lebih dulu


def test_exception_di_fetch_tidak_mematikan_job(monkeypatch):
    async def boom(client, channel):
        raise RuntimeError("bug")

    monkeypatch.setattr(p, "fetch_channel", boom)
    ch = SimpleNamespace(device_id="NODE_02", channel_id="2")
    out = asyncio.run(p.sync_channel(ch))
    assert out["nodes"]["NODE_02"]["status"] == "ERROR"
    assert "RuntimeError" in out["nodes"]["NODE_02"]["error"]
