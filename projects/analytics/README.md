# POORIA Analytics

Append-only event ingestion with read-time aggregation: totals, per-day
buckets, per-event counts, a funnel, CSV export and a dashboard whose charts
are inline SVG.

| | |
|---|---|
| Port | `8089` |
| Tests | `por test projects/analytics/tests` — 9 scenarios |

## Quick start

```bash
por run projects/analytics/src/main.pooria
open http://localhost:8089/            # dashboard (admin@example.com / PooriaDemo2026)
open http://localhost:8089/api/docs
```

```bash
TOKEN=$(curl -s -X POST localhost:8089/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"admin@example.com","password":"PooriaDemo2026"}' | grep -o '"token": "[^"]*' | cut -d'"' -f4)

curl -X POST localhost:8089/api/v1/events -H "authorization: Bearer $TOKEN" \
  -H 'content-type: application/json' -d '{"name":"visit","user":"u-42"}'
curl "localhost:8089/api/v1/metrics/overview?days=7" -H "authorization: Bearer $TOKEN"
curl "localhost:8089/api/v1/metrics/funnel?steps=visit,signup,activate" -H "authorization: Bearer $TOKEN"
```

Accounts: `admin@example.com` (`analytics:read analytics:write`) and
`collector@example.com` (`analytics:write` only), password `PooriaDemo2026`.

## API

| Method | Path | Scope |
|---|---|---|
| POST | `/api/v1/auth/login` | – |
| POST | `/api/v1/events` | `analytics:write` |
| POST | `/api/v1/events/batch` | `analytics:write` |
| GET | `/api/v1/metrics/overview` | `analytics:read` |
| GET | `/api/v1/metrics/funnel` | `analytics:read` |
| GET | `/api/v1/events/export.csv` | `analytics:read` |

## Aggregation semantics

* All numbers are computed on read from the raw events in the window, so the
  dashboard can never disagree with the CSV export.
* `by_day` buckets use the store's ISO day key (`YYYY-MM-DD`).
* Funnel steps count **distinct users per step** inside the window; steps are
  not required to happen in order. That is a real simplification and is stated
  here rather than hidden.

## Tests

Write-token requirement, the write-only role being unable to read, name
validation, the 100-event batch cap, batch rejection accounting, overview
totals versus day-bucket sums, funnel narrowing, CSV header and row count, and
the dashboard's session requirement plus SVG output.

## Known limitations

* No retention windows, cohorts or sessionisation; no unique-visitor hashing.
* Ingestion is synchronous: a batch writes record by record.
* Charts are static SVG — no tooltips beyond `<title>`, no zoom.
