# JSON API guide

The API framework turns a POORIA Web app into a JSON service with one consistent envelope, JWT
scopes, pagination, filtering, rate limits and a generated OpenAPI document.

## Envelope

Every successful response:

```json
{"data": { }, "ok": true}
```

Every failure:

```json
{"error": {"code": "not_found", "message": "no device with id dev-9"}, "ok": false}
```

Codes: `bad_request` (400), `unauthorized` (401), `forbidden` (403), `not_found` (404),
`conflict` (409), `rate_limited` (429), `server_error` (500), plus route-specific codes such as
`account_locked` (423) in the authentication service.

## Building a router

```pooria
let r be api.router({
  "title": "Inventory API",
  "version": "1.0.0",
  "description": "Devices, stats and audit",
  "secret": cfg.secret,
  "log": true,
  "rate": 240
}).
api.health(r).

api.get(r, "/api/v1/devices", "List devices", "devices:read", function(req as Request) as Map[Any, Any]
  return api.list_response(req, orm.all(db, "devices"), ["name", "site", "status"]).
end).

api.install_docs(r).
bootstrap.serve(r.app, cfg, "...")
```

`router` installs, in order: request ids, per-client rate limiting, logging, bearer-token
verification for routes that declare a scope, and JSON error translation. `api.health` adds
`/healthz`; `api.install_docs` adds `/openapi.json` and `/api/docs`.

Registering a route with an empty scope makes it public (`/api/v1/auth/login`).

## Pagination, sorting, search, filtering

`api.list_response(req, docs, searchable_fields)` reads:

| Parameter | Meaning |
| --- | --- |
| `page` (default 1) | 1-based page number |
| `per_page` (default 20, max 100) | page size |
| `sort` (e.g. `-name`, `created_at`) | field, `-` for descending |
| `q` | free-text search across the fields you pass |
| `filter[field]=value` | equality filter |

and returns `{"items": [...], "meta": {"page", "per_page", "total", "pages"}}` inside the
envelope.

## Authentication

```pooria
let token as Text be token.sign({"sub": user_id, "scopes": ["devices:read"]}, secret, 3600).
```

Clients send `authorization: Bearer <jws>`. The router verifies the signature, expiry and the scope
declared on the route. Missing scope → 403; missing or broken token → 401.

## Errors from handlers

Return a helper (`API.bad_request`, `API.unauthorized`, `API.conflict`, …) or raise a message
prefixed `API:` — the middleware converts those into the envelope. Anything else becomes a 500 with
`server_error`, which is why handlers validate first.

## 404 semantics and a documented trade-off

`Web.dispatch` returns its own 404 without running middleware when no pattern matches. The
framework therefore registers explicit fallbacks (`api.fallback(r, "/api", depth)`) so a typo under
`/api` still gets the JSON envelope. The trade-off: a *wrong method* on a known path returns this
404 instead of a 405, because the fallback pattern matches first. `projects/rest-api` documents the
same behaviour in its README.

## OpenAPI

`/openapi.json` describes every registered route, its summary and required scope, with templated
paths converted from `:id` to `{id}`. `/api/docs` renders a browsable HTML view of the same
document. Neither endpoint requires authentication — they describe the contract, not the data.

Pagination parameters are described generically; per-field schemas are not inferred from the ORM,
because the runtime has no reflection.

## Rate limiting

`rate_limit_middleware(name, limit, window_ms)` counts per client key (bearer subject when present,
otherwise the socket address). `router`'s `rate` option sets the limit per minute; exceeding it
returns 429 with `rate_limited`. The counter lives in process memory, so it is per instance.

## Testing an API

```pooria
use "../../../frameworks/testing/http".

let resp be http.post(web, "/api/v1/auth/login", JSON.stringify({"email": "admin@example.com", "password": "PooriaDemo2026"})).
let token as Text be values.text_of(values.map_of(Conversion.expect_map(http.json(resp)), "data"), "token", "").
let list be http.with_auth(web, "GET", "/api/v1/devices", "", token).
testkit.equal_int(http.status(list), 200, "list").
```

`http.request(app, method, path, body, headers)` — body before headers. The `with_auth` helper fills
in the bearer header and JSON content type.
