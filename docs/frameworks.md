# Framework reference

Twenty modules in nine families, all POORIA, all used by the projects in this repository. Import
them with a relative path from your project's `src/` directory, for example:

```pooria
use "../../../frameworks/web/html".
use "../../../frameworks/orm/orm".
```

Nothing here is a stub: every function listed is called by at least one project or test.

## core — `values`, `random`

`values` exists so that application code is not a wall of `Conversion.expect_*` calls.

| Function | Purpose |
| --- | --- |
| `text_of(m, key, fallback)` `int_of` `num_of` `bool_of` `list_of` `map_of` | typed reads with defaults |
| `has`, `merge`, `copy` | map helpers that never mutate the source |
| `now_ms`, `iso(ms)`, `iso_now`, `day_key(ms)`, `parse_iso(text, fallback)` | time as integers and ISO text |
| `slugify`, `truncate`, `words`, `unique`, `clamp_int`, `round2`, `percent` | text and number utilities |
| `group_by(docs, field)` `count_by(docs, field)` | aggregation returning `[[key, count], …]` |
| `floor_div`, `floor_mod`, `pad2`, `civil_from_days`, `days_from_civil` | date arithmetic without libc |

`random` reads `/dev/urandom` through `Binary` and exposes `bytes(n)`, `hex(n)`, `token(n)`,
`int_below(n)` and `uuid()`, falling back to a seeded generator when the device is unavailable
(`secure_source_available()` reports which one you got).

## validation — `validate`

Rules are data:

```pooria
let spec as Map[Any, Any] be {
  "email": {"required": true, "type": "text", "email": true, "trim": true},
  "age": {"type": "int", "min": 18},
  "plan": {"type": "text", "one_of": ["free", "pro"]}
}.
let result as Map[Any, Any] be validate.check(input, spec, false).
```

| Function | Purpose |
| --- | --- |
| `check(input, spec, allow_extra)` | full run → `{ok, values, errors}` |
| `require_valid(...)` | raises on the first error (API routes) |
| `first_error(result)` | the message a page shows |
| `password_errors(text)` | length/class policy used by every account-creation path |
| `is_email`, `is_slug`, `is_date` | the small predicates behind the rules |

Rules: `required`, `type` (`text|int|num|bool|list|map`), `min_len`, `max_len`, `min`, `max`,
`email`, `slug`, `date`, `one_of`, `max_items`, `trim`, `password`. Empty optional text is treated
as absent, and extra keys are dropped unless allowed.

## auth

| Module | Contents |
| --- | --- |
| `sha256` | `hash_text`, `hex_text`, `hex_bytes`, `equal_digest`; pure POORIA compression with a nibble-table XOR |
| `hmac` | `hmac_bytes`, `hmac_hex`, `pbkdf2`, `pbkdf2_hex` |
| `password` | `hash_with(text, iterations)`, `hash`, `verify`, `needs_rehash`, `iterations_of` |
| `token` | HS256 JWS: `sign(claims, secret, ttl)`, `verify(token, secret, leeway)`, `seconds_left` |
| `rbac` | `expand(role_table, roles)` → deduplicated scope list |
| `guard` | bearer-token middleware: `protect(secret, scope)` (Web middleware), `require(req, secret, scope)`, `subject(req)`, `scopes(req)` |
| `sessions` | in-memory sessions: `create`, `get`, `valid`, `destroy`, `destroy_subject`, `csrf(sid)`, `cookie(sid, ttl, secure)`, `sid_from(req)` |

## orm — `orm`, `query`, `schema`

`orm` is the document layer over POORIA DB.

| Function | Purpose |
| --- | --- |
| `put(db, coll, doc)` | insert with a generated id plus `created_at`/`updated_at` |
| `get`, `exists`, `update(db, coll, id, patch)`, `remove` | single-document operations |
| `all(db, coll)`, `ids(db, coll)`, `count(db, coll)` | collection reads |
| `find_by(db, coll, field, value)` | first match (empty map when absent) |
| `upsert_by(db, coll, field, value, doc)` | idempotent write keyed by a natural field |
| `increment`, `append_item` | atomic-ish field updates |
| `transaction(db, body)` | begin/commit/rollback — **see the durability caveat in `database.md`** |

`query` adds list-level work in memory: `sort_by(docs, field, descending)`, `search(docs, fields,
text)` (ranked by term hits), `filter_eq`, `paginate`, `parse_params`.

`schema` gives collections a declared shape and a migration log:

```pooria
schema.migrate(db, [
  {"name": "001-devices", "up": function() as Void
    schema.define(db, "devices", {"name": {"type": "text", "required": true}}).
  end}
]).
```

Each migration runs once, is recorded, and re-running `migrate` is a no-op.

## web — `html`, `sessionauth`

`html` builds escaped markup: `page(options, content)`, `respond`, `escape`, `link`, `table`,
`card`, `h1(title, lede)`, `form`, `input`, `textarea`, `select(name, options, selected)`,
`field`, `button`, `button_secondary`, `badge`, `status_badge`, `flash`, `nl2br`,
`date_human`, `money`, `pager`, `css`. `page` accepts `title`, `site`, `nav`,
`active`, `who`, `footer`.

`sessionauth` glues sessions to routes:

```pooria
sessionauth.install(app, "/", authenticate, scopes_for).   # GET/POST /login, POST /logout
Web.get(app, "/admin", function(req as Request) as Map[Any, Any]
  sessionauth.require(req, "cms:write").                   # raises redirect:/forbidden:
  ...
end).
```

`require` raises `redirect:`, `forbidden:` or `auth:`; `middleware()` converts those into a 302, a
403 page that names the missing scope, or a 401. `verify_csrf` compares the posted `_csrf` with the
session's token, and `csrf_field(req)` renders the hidden input.

## api — `api`

`api.router({title, version, description, secret, log, rate})` returns a router whose `.app` is a
Web app with JWT guard, rate limiting, request ids, logging and JSON error envelopes.

`get/post/put/patch/del(router, path, summary, scope, handler)` register routes;
`list_response(req, docs, searchable)` applies `page`, `per_page`, `sort`, `q`, `filter[field]`;
`health`, `openapi`, `install_docs` add `/healthz`, `/openapi.json` and `/api/docs`; `fallback`
keeps 404s inside the envelope.

## cli — `cli`

`app(name, version, description)`, `command(app, name, summary, handler)`,
`flag_text/flag_int/flag_bool`, `positional`, `require_positional`, `table`, `kv`, `usage`,
`run(app, argv)`, `words(line)` (quote-aware tokeniser), `dispatch(app, env_name, prompt)`.

## testing — `testkit`, `http`

`testkit.suite(name)`, `test(suite, title, block)`, assertions (`equal_int`, `equal_text`,
`equal_bool`, `truth`, `falsity`, `contains`, `near`, `raises`, `fail_with`), `finish(suite)`.

`http` drives an app in process: `request(app, method, path, body, headers)`, `get`, `post`,
`with_auth`, `status`, `body`, `header`, `json`, plus the browser shape — `submit(app, path,
fields, cookie)`, `browser_get`, `session_cookie`, `login_form`, `extract_csrf`, `csrf_token`.
Tests therefore cover sessions and CSRF without a socket.

## stack — `bootstrap`

`config(options)` reads `PORT`, `DB_PATH`, `BASE_URL`, `APP_SECRET` and `POORIA_ENV`; `open_db`,
`close_db`, `ensure_dir`, `seed_once`, `banner`, `serve(app, cfg, hint)`. `serve` binds
`0.0.0.0`, logs one line per request when enabled, and shuts down on SIGINT/SIGTERM.
