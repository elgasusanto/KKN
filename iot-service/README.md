# RESIK IoT Service — Task 3.02

FastAPI service that polls the four project ThingSpeak channels (`NODE_01`–`NODE_04`), sanitizes incoming feeds, isolates per-channel network errors, and exposes the latest readings through HTTP endpoints.

## Important: database-free development mode

This version intentionally does **not** connect to MySQL. Readings are held in process memory for development and testing (up to `MAX_MEMORY_RECORDS` per category list). They disappear when the service restarts. This is not production persistence.

When the database schema from Task 2 is approved, replace the temporary storage section in `app/processor.py` with the agreed repository/storage implementation. Do not invent a parallel schema here.

## Project channels

| Device | Channel ID | Category | Polling Interval | Endpoint |
|---|---:|---|---:|---|
| NODE_01 | 3620156 | Organic waste capacity | 30 seconds | `GET /telemetry/latest` |
| NODE_02 | 3618247 | Composting monitoring | 300 seconds (5 min) | `GET /compost/latest` |
| NODE_03 | 3620683 | Organic waste capacity | 30 seconds | `GET /telemetry/latest` |
| NODE_04 | 3619489 | Waste bank scale | 60 seconds (1 min) | `GET /scale/latest` |

### ThingSpeak field mapping

- **`NODE_01` & `NODE_03` (Organic waste capacity):**
  - `field1`: `weight_kg` (kg)
  - `field2`: `distance_cm` (cm)
  - `field3`: `fill_percentage` (0–100)
  - `field4`: `status` (device status)
- **`NODE_02` (Composting monitoring):**
  - `field1`: `temperature`
  - `field2`: `soil_adc`
  - `field3`: `humidity`
- **`NODE_04` (Waste bank scale):**
  - `field1`: `waste_type` (required, non-empty)
  - `field2`: `weight_kg` (required, non-negative number)

## Environment configuration (`.env`)

Copy `.env.example` to `.env` and fill in the four **ThingSpeak Read API Keys**. Do not commit `.env`.

| Variable | Required | Default | Description |
|---|---|---|---|
| `THINGSPEAK_CHANNEL_1`–`4` | No | Channel IDs above | Override ThingSpeak channel ID for `NODE_01`–`NODE_04` |
| `THINGSPEAK_KEY_1`–`4` | Yes | `""` | ThingSpeak Read API Key for `NODE_01`–`NODE_04` |
| `THINGSPEAK_RESULTS` | No | `1` | Number of latest feeds fetched per request |
| `THINGSPEAK_TIMEOUT` | No | `10` | HTTP request timeout in seconds |
| `MAX_MEMORY_RECORDS` | No | `500` | Maximum records retained per category list in memory |

## Windows setup (PowerShell)

Run these commands from the `iot-service` directory:

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
Copy-Item .env.example .env
notepad .env
```

## Run

```powershell
uvicorn app.main:app --reload
```

If the Laravel backend is already using port `8000`, run this service on a different port:

```powershell
uvicorn app.main:app --reload --port 8001
```

Open:

- http://127.0.0.1:8000/
- http://127.0.0.1:8000/health
- http://127.0.0.1:8000/docs
- http://127.0.0.1:8000/telemetry/latest
- http://127.0.0.1:8000/compost/latest
- http://127.0.0.1:8000/scale/latest

The scheduler polls each channel using its configured interval (`NODE_01` 30s, `NODE_02` 300s, `NODE_03` 30s, `NODE_04` 60s). An initial synchronization is also performed automatically when the service starts.

## Live integration test & verification

1. Check service and per-node connection status (all four nodes should show `connection: "CONNECTED"` and `read_api_key_configured: true`):

```powershell
Invoke-RestMethod http://127.0.0.1:8000/health | ConvertTo-Json -Depth 6
```

2. Trigger a manual sync and verify deduplication (a second call before a new ThingSpeak feed arrives should return `inserted: 0` without increasing `total_records_in_memory`):

```powershell
Invoke-RestMethod -Method Post http://127.0.0.1:8000/sync/thingspeak | ConvertTo-Json -Depth 6
```

3. Inspect latest readings by category:

```powershell
Invoke-RestMethod http://127.0.0.1:8000/telemetry/latest | ConvertTo-Json -Depth 6
Invoke-RestMethod http://127.0.0.1:8000/compost/latest | ConvertTo-Json -Depth 6
Invoke-RestMethod http://127.0.0.1:8000/scale/latest | ConvertTo-Json -Depth 6
```

## Logs

Logs are written to both the console and `logs/iot-service.log` (rotating file handler: 1 MB max, 3 backups). Both `.env` and `logs/` are ignored by Git.

- `httpx` and `httpcore` loggers are set to `WARNING` so ThingSpeak Read API keys in query strings are never written to log files.
- To inspect the latest pull logs:

```powershell
Get-Content logs\iot-service.log -Tail 50
```

Look for a summary entry confirming all four channels succeeded, e.g.:

```text
Penarikan selesai: ok=['NODE_01', 'NODE_02', 'NODE_03', 'NODE_04'] gagal=-
```

## Tests

```powershell
pytest -q
```

Tests mock ThingSpeak HTTP responses; they do not require API keys, an internet connection, or MySQL.

## Endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/` | Service information |
| GET | `/health` | Service status, database placeholder, and per-node ThingSpeak connection & error tracking |
| GET | `/telemetry/latest` | Latest organic waste readings (`NODE_01`, `NODE_03`) and active/inactive status of all nodes |
| GET | `/compost/latest` | Latest composting readings (`NODE_02`) |
| GET | `/scale/latest` | Latest waste bank scale readings (`NODE_04`) |
| POST | `/sync/thingspeak` | Trigger a manual poll across all four channels |

## Notes

- **Network error isolation:** A failed channel does not stop processing the other channels. Temporary errors (HTTP `429`, HTTP `5xx`, timeouts, and network errors) are retried up to 2 times with exponential backoff (respecting `Retry-After` capped at 5s) within a 15s per-node fetch deadline. Other `4xx` responses are not retried.
- **Non-blocking sync lock:** `sync_lock` is only held while updating in-memory state and records, not while waiting for ThingSpeak HTTP responses.
- **Health tracking:** `/health` reports `connection`, `last_sync`, `last_success`, `last_error_at`, `consecutive_failures`, `polling_interval_seconds`, and `read_api_key_configured` for each node.
- **Deduplication:** Uses `(device_id, external_entry_id)` in memory. This resets on restart and is not a substitute for a database unique constraint.
- **Sanitization:**
  - For `NODE_01`/`NODE_03`, `ERROR`, missing, or invalid distance/fill values become `null` and status becomes `GANGGUAN`; negative or invalid weight becomes `0.0`.
  - For `NODE_04`, feeds with a missing `waste_type` or negative/invalid `weight_kg` are skipped and logged as invalid.
- **Activity status:** Device `ACTIVE`/`INACTIVE` status is calculated from the timestamp of the latest ThingSpeak feed (`last_data_at`), not from backend polling time (`last_sync`). The stale threshold is twice the configured polling interval.
- **Timezone:** ThingSpeak UTC timestamps are converted to `Asia/Jakarta` (WIB).
