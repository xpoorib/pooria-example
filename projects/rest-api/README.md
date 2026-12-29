# POORIA Device Inventory API

A JSON REST API for tracking network devices: JWT authentication with scopes,
cursor-free page/page-size pagination, filtering, sorting, search, per-route
rate limiting, an audit trail and a generated OpenAPI 3 document.

| | |
|---|---|
| Port | `8099` |
| Language | POORIA (100% of application logic) |
| Storage | POORIA DB (`data/rest-api.db`) |
| Tests | `por test projects/rest-api/tests` — 13 assertions |

## Quick start

```bash
por run projects/rest-api/src/main.pooria
```

```bash
TOKEN=$(curl -s -X POST localhost:8099/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"admin@example.com","password":"PooriaDemo2026"}' \
  | sed -n 's/.*"token": "\([^"]*\)".*/\1/p')

curl -s localhost:8099/api/v1/devices?per_page=2\&filter\[status\]=online \
  -H "authorization: Bearer $TOKEN"
curl -s localhost:8099/api/v1/stats -H "authorization: Bearer $TOKEN"
open http://localhost:8099/api/docs
```

Demo accounts: `admin@example.com` (all scopes) and `viewer@example.com`
(`devices:read`), password `PooriaDemo2026`.

## Endpoints

| Method | Path | Scope |
|---|---|---|
| GET | `/healthz` | – |
| POST | `/api/v1/auth/login` | – |
| GET | `/api/v1/devices` | `devices:read` |
| POST | `/api/v1/devices` | `devices:write` |
| GET | `/api/v1/devices/:id` | `devices:read` |
| PATCH | `/api/v1/devices/:id` | `devices:write` |
| DELETE | `/api/v1/devices/:id` | `devices:write` |
| GET | `/api/v1/stats` | `devices:read` |
| GET | `/api/v1/audit` | `devices:read` |
| GET | `/openapi.json`, `/api/docs` | – |

Query parameters: `page`, `per_page` (max 100), `sort` (e.g. `-name`),
`q`, and `filter[field]=value`.

## Response shape

```json
{"data": {"items": [], "meta": {"page": 1, "per_page": 2, "total": 7, "pages": 4}}, "ok": true}
{"error": {"code": "unauthorized", "message": "..."}, "ok": false}
```

## Design notes

* Tokens are HS256 JWTs (1 hour) signed with `APP_SECRET`; an ephemeral secret
  is generated with a warning when it is unset.
* Every write is recorded in `audit` with the caller, action and timestamp.
* Rate limiting is a fixed window per client key (default 240 requests/minute).

## Known limitations

* Filtering is equality-only; there are no range or `OR` filters.
* Pagination is offset based, so concurrent writes can shift a page window.
* A wrong HTTP method under `/api` returns the JSON 404 envelope instead of a
  405, because the explicit fallback route matches first (see
  `docs/api.md`).
* The runtime executes POORIA directly, so throughput is far below a compiled
  service: this is a demonstration API, not a benchmark.
