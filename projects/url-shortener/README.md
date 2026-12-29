# POORIA Shortlinks

A URL shortener with two fronts: a JSON API for link management and a
cookie-session dashboard with per-day and per-referrer click analytics.

| | |
|---|---|
| Port | `8083` |
| Tests | `por test projects/url-shortener/tests` — 10 scenarios |

## Quick start

```bash
por run projects/url-shortener/src/main.pooria
open http://localhost:8083/dashboard      # admin@example.com / PooriaDemo2026
open http://localhost:8083/lang           # seeded short link
```

```bash
TOKEN=$(curl -s -X POST localhost:8083/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"admin@example.com","password":"PooriaDemo2026"}' | grep -o '"token": "[^"]*' | cut -d'"' -f4)

curl -X POST localhost:8083/api/v1/links -H "authorization: Bearer $TOKEN" \
  -H 'content-type: application/json' -d '{"url":"https://example.com/docs","code":"docs"}'
curl localhost:8083/api/v1/links/docs -H "authorization: Bearer $TOKEN"
```

## API

| Method | Path | Scope |
|---|---|---|
| POST | `/api/v1/auth/login` | – |
| POST | `/api/v1/links` | `links:write` |
| GET | `/api/v1/links` | `links:read` |
| GET | `/api/v1/links/:code` | `links:read` |
| DELETE | `/api/v1/links/:code` | `links:write` |
| GET | `/:code` | public redirect |

## Design notes

* Codes are random base62 strings from an alphabet without look-alike
  characters (`0`, `1`, `l`, `o` are excluded). Custom codes may use `a-z`,
  `0-9` and `-`.
* Only absolute `http://` and `https://` targets are accepted — a shortener
  that redirects to `javascript:` is an XSS gadget.
* Clicks are recorded before the redirect and never fail the request;
  redirects are sent with `Cache-Control: no-store` so caches do not hide
  traffic.
* Disabling a link returns 410 Gone and keeps its analytics.

## Tests

Creation rules, unauthenticated access, redirects, click aggregation, invalid
targets, duplicate codes, generated-code uniqueness, disabling, 404s, the
dashboard and the OpenAPI document.

## Known limitations

* Click analytics are per-day and per-referrer only; no unique-visitor logic.
* The `/:code` route is registered last, so any future single-segment HTML
  route must be declared before it.
* Rate limiting is per process, not shared between instances.
