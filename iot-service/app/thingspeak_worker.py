
import asyncio
import logging

import httpx

from app.config import CHANNELS, HTTP_TIMEOUT, THINGSPEAK_RESULTS

logger = logging.getLogger(__name__)

THINGSPEAK_URL = "https://api.thingspeak.com"


async def fetch_channel(
    client: httpx.AsyncClient,
    device_id,
    channel_id: str | None = None,
    read_api_key: str | None = None,
) -> dict:
    # Mendukung format lama dan format konfigurasi channel
    if channel_id is None and read_api_key is None:
        channel = device_id
        device_id = channel.device_id
        channel_id = channel.channel_id
        read_api_key = channel.read_api_key

    if not read_api_key:
        return {
            "device_id": device_id,
            "channel_id": channel_id,
            "success": False,
            "error": "Missing ThingSpeak Read API key",
            "feeds": [],
        }

    url = f"{THINGSPEAK_URL}/channels/{channel_id}/feeds.json"

    try:
        response = await client.get(
            url,
            params={
                "api_key": read_api_key,
                "results": THINGSPEAK_RESULTS,
            },
        )

        response.raise_for_status()
        payload = response.json()

        if (
            not isinstance(payload, dict)
            or not isinstance(payload.get("feeds", []), list)
        ):
            raise ValueError("Unexpected ThingSpeak response format")

        return {
            "device_id": device_id,
            "channel_id": channel_id,
            "success": True,
            "error": None,
            "feeds": payload.get("feeds", []),
        }

    except httpx.HTTPStatusError as exc:
        message = f"ThingSpeak returned HTTP {exc.response.status_code}"

    except httpx.RequestError as exc:
        message = f"ThingSpeak network error: {exc}"

    except ValueError as exc:
        message = f"Invalid ThingSpeak response: {exc}"

    logger.warning("%s fetch failed: %s", device_id, message)

    return {
        "device_id": device_id,
        "channel_id": channel_id,
        "success": False,
        "error": message,
        "feeds": [],
    }


async def fetch_all_channels(
    client: httpx.AsyncClient | None = None,
) -> list[dict]:

    if client is not None:
        return await asyncio.gather(
            *[
                fetch_channel(client, channel)
                for channel in CHANNELS
            ]
        )

    async with httpx.AsyncClient(timeout=HTTP_TIMEOUT) as owned_client:
        return await fetch_all_channels(owned_client)
