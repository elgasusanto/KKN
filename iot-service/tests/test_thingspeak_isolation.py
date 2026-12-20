import asyncio
from types import SimpleNamespace

import httpx
import pytest

from app import thingspeak_worker as w

GOOD = {"channel": {"id": 1}, "feeds": [{"entry_id": 10, "field1": "27.5"}]}

CHANNELS = [
    SimpleNamespace(device_id="NODE_01", channel_id="111", read_api_key="K1"),
    SimpleNamespace(device_id="NODE_02", channel_id="222", read_api_key="K2"),
    SimpleNamespace(device_id="NODE_03", channel_id="333", read_api_key="K3"),
]


@pytest.fixture(autouse=True)
def _setup(monkeypatch):
    monkeypatch.setattr(w, "CHANNELS", CHANNELS)

    async def fast_sleep(_):
        return None

    monkeypatch.setattr(w.asyncio, "sleep", fast_sleep)


def run(coro):
    return asyncio.run(coro)


def client_for(handler):
    return httpx.AsyncClient(transport=httpx.MockTransport(handler))


def by_device(results):
    return {r["device_id"]: r for r in results}


def test_semua_node_sukses():
    async def go():
        async with client_for(lambda r: httpx.Response(200, json=GOOD)) as c:
            return await w.fetch_all_channels(c)
    res = by_device(run(go()))
    assert all(r["success"] for r in res.values())


def test_node2_500_node_lain_tetap_sukses():
    """Kriteria utama subtask 3.02."""
    def handler(req):
        if "/channels/222/" in str(req.url):
            return httpx.Response(500)
        return httpx.Response(200, json=GOOD)

    async def go():
        async with client_for(handler) as c:
            return await w.fetch_all_channels(c)
    res = by_device(run(go()))
    assert res["NODE_01"]["success"] and res["NODE_03"]["success"]
    assert not res["NODE_02"]["success"]
    assert "HTTP 500" in res["NODE_02"]["error"]


def test_timeout_node3_tidak_mengganggu_lainnya():
    def handler(req):
        if "/channels/333/" in str(req.url):
            raise httpx.ReadTimeout("lambat", request=req)
        return httpx.Response(200, json=GOOD)

    async def go():
        async with client_for(handler) as c:
            return await w.fetch_all_channels(c)
    res = by_device(run(go()))
    assert res["NODE_01"]["success"] and res["NODE_02"]["success"]
    assert not res["NODE_03"]["success"] and "timeout" in res["NODE_03"]["error"].lower()


def test_429_lalu_pulih_lewat_retry():
    seq = iter([httpx.Response(429, headers={"Retry-After": "1"}),
                httpx.Response(200, json=GOOD)])

    async def go():
        async with client_for(lambda r: next(seq)) as c:
            return await w.fetch_channel(c, CHANNELS[1])
    assert run(go())["success"] is True


def test_500_diulang_sebanyak_batas():
    calls = []

    def handler(req):
        calls.append(1)
        return httpx.Response(500)

    async def go():
        async with client_for(handler) as c:
            return await w.fetch_channel(c, CHANNELS[1])
    assert run(go())["success"] is False
    assert len(calls) == 1 + w.MAX_RETRIES


def test_401_tidak_diulang():
    calls = []

    def handler(req):
        calls.append(1)
        return httpx.Response(401)

    async def go():
        async with client_for(handler) as c:
            return await w.fetch_channel(c, CHANNELS[0])
    r = run(go())
    assert r["success"] is False and "401" in r["error"]
    assert len(calls) == 1


def test_exception_tak_terduga_tidak_mematikan_node_lain(monkeypatch):
    original = w.fetch_channel

    async def flaky(client, channel, *a, **kw):
        if channel.device_id == "NODE_01":
            raise RuntimeError("bug tak terduga")
        return await original(client, channel, *a, **kw)

    monkeypatch.setattr(w, "fetch_channel", flaky)

    async def go():
        async with client_for(lambda r: httpx.Response(200, json=GOOD)) as c:
            return await w.fetch_all_channels(c)
    res = by_device(run(go()))
    assert not res["NODE_01"]["success"] and "RuntimeError" in res["NODE_01"]["error"]
    assert res["NODE_02"]["success"] and res["NODE_03"]["success"]


def test_format_respons_aneh_ditolak():
    async def go():
        async with client_for(lambda r: httpx.Response(200, text="-1")) as c:
            return await w.fetch_channel(c, CHANNELS[0])
    assert run(go())["success"] is False


def test_api_key_kosong_dicatat():
    ch = SimpleNamespace(device_id="NODE_01", channel_id="111", read_api_key="")

    async def go():
        async with client_for(lambda r: httpx.Response(200, json=GOOD)) as c:
            return await w.fetch_channel(c, ch)
    r = run(go())
    assert r["success"] is False and "API key" in r["error"]
