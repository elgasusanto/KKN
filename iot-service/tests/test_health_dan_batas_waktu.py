"""Lanjutan Subtask 3.02: riwayat koneksi di /health dan batas waktu per node."""

import asyncio
import time
import types

import httpx

from app import main as m
from app import thingspeak_worker as w
from app.processor import node_status

CHANNEL = types.SimpleNamespace(device_id="NODE_03", channel_id="1", read_api_key="dummy")


def _fetch(handler):
    async def run():
        async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
            started = time.monotonic()
            result = await w.fetch_channel(client, CHANNEL)
            return result, time.monotonic() - started

    return asyncio.run(run())


def test_health_menampilkan_riwayat_koneksi_node():
    node_status["NODE_02"].update(
        status="ERROR",
        error="ThingSpeak returned HTTP 500",
        last_success="2026-12-19T08:00:00+07:00",
        last_error_at="2026-12-19T08:05:00+07:00",
        consecutive_failures=3,
    )

    node = asyncio.run(m.health())["thingspeak"]["nodes"]["NODE_02"]

    assert node["last_success"] == "2026-12-19T08:00:00+07:00"
    assert node["last_error_at"] == "2026-12-19T08:05:00+07:00"
    assert node["consecutive_failures"] == 3


def test_total_waktu_tidak_melewati_batas_per_node(monkeypatch):
    # ThingSpeak menggantung jauh lebih lama dari batas per node.
    monkeypatch.setattr(w, "FETCH_DEADLINE", 0.6)
    monkeypatch.setattr(w, "BACKOFF_BASE", 0.05)
    monkeypatch.setattr(w, "HTTP_TIMEOUT", 10.0)

    async def hang(request):
        await asyncio.sleep(5)
        return httpx.Response(200, json={"feeds": []})

    result, took = _fetch(hang)

    assert result["success"] is False
    assert "timeout" in result["error"].lower()
    assert took < 0.6 + 0.25


def test_retry_tetap_dilakukan_jika_waktu_masih_cukup(monkeypatch):
    monkeypatch.setattr(w, "FETCH_DEADLINE", 3.0)
    monkeypatch.setattr(w, "BACKOFF_BASE", 0.05)
    monkeypatch.setattr(w, "HTTP_TIMEOUT", 0.3)
    calls = []

    async def hang_once(request):
        calls.append(1)
        if len(calls) == 1:
            await asyncio.sleep(5)  # percobaan pertama menggantung -> dipotong 0.3s
        return httpx.Response(200, json={"feeds": [{"entry_id": 1}]})

    result, took = _fetch(hang_once)

    assert result["success"] is True
    assert len(calls) == 2
    assert took < 1.0


def test_retry_dilewati_jika_sisa_waktu_terlalu_sedikit(monkeypatch):
    # Setelah percobaan pertama (0.4s) + jeda (0.05s) hanya tersisa 0.15s,
    # kurang dari MIN_ATTEMPT_SECONDS, jadi tidak dicoba ulang.
    monkeypatch.setattr(w, "FETCH_DEADLINE", 0.6)
    monkeypatch.setattr(w, "BACKOFF_BASE", 0.05)
    monkeypatch.setattr(w, "HTTP_TIMEOUT", 0.4)
    calls = []

    async def hang(request):
        calls.append(1)
        await asyncio.sleep(5)
        return httpx.Response(200, json={"feeds": []})

    result, _ = _fetch(hang)

    assert result["success"] is False
    assert len(calls) == 1
