import asyncio
import logging
import time

import httpx

from app import config
from app.config import CHANNELS, HTTP_TIMEOUT, THINGSPEAK_RESULTS

logger = logging.getLogger(__name__)

THINGSPEAK_URL = "https://api.thingspeak.com"

# --- Subtask 3.02: isolasi error jaringan --------------------------------
# Nilai bisa diubah lewat app/config.py (opsional); jika tidak ada, pakai default.
MAX_RETRIES = getattr(config, "THINGSPEAK_MAX_RETRIES", 2)        # total percobaan = 1 + 2
BACKOFF_BASE = getattr(config, "THINGSPEAK_BACKOFF_BASE", 1.0)    # jeda: 1s, 2s, ...
FETCH_DEADLINE = getattr(config, "THINGSPEAK_FETCH_DEADLINE", 15.0)  # < interval scheduler 20s
MAX_RETRY_AFTER = 5.0
# Retry hanya dilakukan jika setelah jeda masih tersisa waktu minimal ini;
# percobaan dengan sisa waktu sangat kecil hampir pasti timeout.
MIN_ATTEMPT_SECONDS = 0.5


def _failure(device_id, channel_id, message: str) -> dict:
    return {
        "device_id": device_id,
        "channel_id": channel_id,
        "success": False,
        "error": message,
        "feeds": [],
    }


def _retry_after_seconds(response: httpx.Response) -> float | None:
    raw = response.headers.get("Retry-After")
    if raw and raw.strip().isdigit():
        return min(float(raw), MAX_RETRY_AFTER)
    return None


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
        message = "Missing ThingSpeak Read API key"
        logger.error("[%s] %s", device_id, message)
        return _failure(device_id, channel_id, message)

    url = f"{THINGSPEAK_URL}/channels/{channel_id}/feeds.json"
    started = time.monotonic()
    attempt = 0

    while True:
        attempt += 1
        retryable = False
        retry_after = None

        # Batas waktu tiap request = sisa waktu node (maks. HTTP_TIMEOUT), supaya
        # total semua percobaan + jeda tidak pernah melewati FETCH_DEADLINE.
        # timeout httpx berlaku per fase (connect/read/...), jadi wait_for dipakai
        # sebagai batas keras untuk seluruh request.
        remaining = FETCH_DEADLINE - (time.monotonic() - started)
        request_timeout = min(HTTP_TIMEOUT, remaining)

        try:
            response = await asyncio.wait_for(
                client.get(
                    url,
                    params={
                        "api_key": read_api_key,
                        "results": THINGSPEAK_RESULTS,
                    },
                    timeout=request_timeout,
                ),
                timeout=request_timeout,
            )

            if response.status_code == 429 or response.status_code >= 500:
                # gangguan sementara di sisi ThingSpeak -> layak dicoba ulang
                retryable = True
                if response.status_code == 429:
                    retry_after = _retry_after_seconds(response)
                message = f"ThingSpeak returned HTTP {response.status_code}"
            else:
                response.raise_for_status()   # 4xx lain: tidak di-retry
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

        except httpx.TimeoutException as exc:
            retryable = True
            message = f"ThingSpeak timeout: {type(exc).__name__}"

        except httpx.RequestError as exc:
            retryable = True
            message = f"ThingSpeak network error: {exc}"

        except asyncio.TimeoutError:
            # batas keras dari wait_for (sisa waktu node habis)
            retryable = True
            message = f"ThingSpeak timeout: melewati {request_timeout:.1f}s"

        except ValueError as exc:
            message = f"Invalid ThingSpeak response: {exc}"

        except Exception as exc:  # jaring pengaman: error tak terduga
            logger.exception("[%s] error tak terduga saat fetch", device_id)
            message = f"Unexpected error: {type(exc).__name__}: {exc}"

        # ---- sampai sini: gagal. Coba ulang jika masuk akal.
        if retryable and attempt <= MAX_RETRIES:
            wait = retry_after if retry_after is not None else BACKOFF_BASE * (2 ** (attempt - 1))
            if time.monotonic() - started + wait + MIN_ATTEMPT_SECONDS <= FETCH_DEADLINE:
                logger.warning("[%s] %s, retry %d/%d dalam %.1fs",
                               device_id, message, attempt, MAX_RETRIES, wait)
                await asyncio.sleep(wait)
                continue
            logger.warning("[%s] %s, retry dibatalkan (melewati batas %.1fs)",
                           device_id, message, FETCH_DEADLINE)
        break

    logger.error("[%s] fetch GAGAL setelah %d percobaan: %s", device_id, attempt, message)
    return _failure(device_id, channel_id, message)


async def fetch_all_channels(
    client: httpx.AsyncClient | None = None,
) -> list[dict]:

    if client is not None:
        results = await asyncio.gather(
            *[fetch_channel(client, channel) for channel in CHANNELS],
            return_exceptions=True,   # satu node melempar error tidak membatalkan node lain
        )

        safe_results: list[dict] = []
        for channel, result in zip(CHANNELS, results):
            if isinstance(result, asyncio.CancelledError):
                raise result
            if isinstance(result, BaseException):
                device_id = getattr(channel, "device_id", "unknown")
                message = f"Unhandled fetch error: {type(result).__name__}: {result}"
                logger.error("[%s] %s", device_id, message,
                             exc_info=(type(result), result, result.__traceback__))
                result = _failure(device_id, getattr(channel, "channel_id", None), message)
            safe_results.append(result)

        failed = [r["device_id"] for r in safe_results if not r["success"]]
        ok = [r["device_id"] for r in safe_results if r["success"]]
        logger.log(logging.WARNING if failed else logging.INFO,
                   "Penarikan selesai: ok=%s gagal=%s", ok or "-", failed or "-")
        return safe_results

    async with httpx.AsyncClient(timeout=HTTP_TIMEOUT) as owned_client:
        return await fetch_all_channels(owned_client)
