# RESIK IoT Service — Task 3.02

FastAPI service that polls the four project ThingSpeak channels, sanitizes incoming feeds, and exposes the latest readings through HTTP endpoints.

## Important: database-free development mode

This version intentionally does **not** connect to MySQL. Readings are held in process memory for development and testing. They disappear when the service restarts. This is not production persistence.

When the database schema from Task 2 is approved, replace the temporary storage section in `app/processor.py` with the agreed repository/storage implementation. Do not invent a parallel schema here.

## Project channels

| Device | Channel |
|---|---:|
| NODE_01 | 3620156 |
| NODE_02 | 3618247 |
| NODE_03 | 3620683 |
| NODE_04 | 3619489 |

ThingSpeak field mapping:

- `field1`: weight (kg)
- `field2`: distance (cm)
- `field3`: fill percentage
- `field4`: device status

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

Fill in the four **ThingSpeak Read API Keys** in `.env`. Do not commit `.env`.

## Run

```powershell
uvicorn app.main:app --reload
```

Open:

- http://127.0.0.1:8000/
- http://127.0.0.1:8000/health
- http://127.0.0.1:8000/docs
- http://127.0.0.1:8000/telemetry/latest

Trigger a manual sync:

```powershell
Invoke-RestMethod -Method Post http://127.0.0.1:8000/sync/thingspeak
```

The scheduler polls each channel using its configured interval: NODE_01 30 seconds, NODE_02 5 minutes, NODE_03 30 seconds, and NODE_04 1 minute. A synchronization is also attempted when the service starts.

## Tests

```powershell
pytest -q
```

Tests mock ThingSpeak HTTP responses; they do not require API keys, an internet connection, or MySQL.

## Endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/` | Service information |
| GET | `/health` | Service, database configuration placeholder, and per-channel ThingSpeak connection status |
| GET | `/telemetry/latest` | Latest organic readings and active/inactive status of all nodes |
| POST | `/sync/thingspeak` | Trigger a manual poll |

## Notes

- A failed channel does not stop processing the other channels.
- Duplicate protection currently uses `(device_id, external_entry_id)` in memory.
- In-memory deduplication resets on restart and is not a substitute for a database unique constraint.
- `ERROR`, missing, or non-numeric distance/fill values become `null`; the status becomes `GANGGUAN`.
- Device `ACTIVE`/`INACTIVE` status is calculated from the timestamp of the latest ThingSpeak feed (`last_data_at`), not from backend polling time (`last_sync`). The stale threshold is twice the configured polling interval.
- Negative or invalid weight becomes `0.0`.
- ThingSpeak UTC timestamps are converted to `Asia/Jakarta` (WIB).
