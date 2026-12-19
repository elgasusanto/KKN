import httpx
import pytest
from app.thingspeak_worker import fetch_channel

@pytest.mark.asyncio
async def test_fetch_channel_parses_feed():
    async def handler(request):
        assert request.url.params["results"] == "1"
        return httpx.Response(200, json={"feeds": [{"entry_id": 10}]})

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
        result = await fetch_channel(client, "NODE_01", "3620156", "read-key")

    assert result["success"] is True
    assert result["feeds"][0]["entry_id"] == 10

@pytest.mark.asyncio
async def test_missing_key_does_not_make_request():
    async with httpx.AsyncClient() as client:
        result = await fetch_channel(client, "NODE_01", "3620156", "")

    assert result["success"] is False
    assert "Missing" in result["error"]

@pytest.mark.asyncio
async def test_http_error_is_returned_per_channel():
    async def handler(request):
        return httpx.Response(429)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as client:
        result = await fetch_channel(client, "NODE_01", "3620156", "read-key")

    assert result["success"] is False
    assert "429" in result["error"]
