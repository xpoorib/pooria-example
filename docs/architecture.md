# Architecture

## The layers

```
application      projects/<name>/src/app.pooria       routes, pages, domain rules
                 projects/<name>/src/main.pooria      configuration + wiring
                 projects/<name>/src/domain.pooria    data model (larger projects)
frameworks       frameworks/{web,api,orm,auth,validation,cli,testing,stack,core}
runtime          POORIA compiler, verifier, bytecode VM, standard library
storage          POORIA DB (pages + WAL + index) or JSON files
```

Dependencies point downwards only: applications import frameworks, frameworks import the standard
library, and nothing imports an application. Within a project, `main` imports `app`, `app` imports
`domain`, and `domain` imports frameworks.

## Request lifecycle (a page in the CMS)

1. `bootstrap.serve` accepts a socket and builds a `Request` (`method`, `path`, `query`, `params`,
   `headers`, `body`).
2. The Web middleware chain runs in registration order: request logging, then
   `sessionauth.middleware()`.
3. `sessionauth.middleware` parses the `pooria_sid` cookie, loads the session, and — for urlencoded
   POSTs — compares `_csrf` with the session token. Mismatch raises `forbidden:`, which the same
   middleware converts into a 403 page.
4. The route handler runs. `sessionauth.require(req, "cms:write")` raises `redirect: /login?next=…`
   when there is no session and `forbidden: …` when the scope is missing.
5. The handler builds HTML with `html.*`, which escapes every interpolated value.
6. The response (`status`, `headers`, `body`) is serialised; `serve` writes it and logs one line.

JSON services replace steps 2–5 with the API router: request id, rate limit, token verification,
handler, envelope.

## Why the module rules exist

Three POORIA 0.1 behaviours shape the code:

* **Definitions must precede use.** Modules are ordered callees-first; the helper in
  `.scratch/toposort.py` used during development is not shipped, but `CONTRIBUTING.md` states the
  rule so reviews catch it.
* **A module's name is its filename.** `frameworks/api/api.pooria` exists under that name so
  `api.router` resolves; a rename breaks callers with `undefined name 'api'`.
* **Module state is per module instance, and record types do not cross module graphs.** Two
  identical-looking imports can produce two instances. The applications therefore pass primitives
  (`Text`, `Int`, `Bool`, `Map[Any, Any]`) across boundaries and open the database inside the module
  that reads it. `app.build(db, secret, log)` takes primitives for the same reason: an earlier
  `build(cfg, db)` produced `argument 1 of 'build': expected Config, got Config`.

## Project anatomy

```
projects/cms/
  pooria.json          name, version, main, pooria constraint
  pooria.lock          empty package list (no third-party dependencies)
  README.md            quick start, design notes, limitations
  src/domain.pooria    collections, migrations, rules, seed data
  src/app.pooria       routes and views
  src/main.pooria      config → migrate → seed → serve
  tests/cms_test.pooria  behaviour tests through the HTTP client
```

Smaller projects merge `domain` into `app` (the forum, file manager and analytics do); the split is
about size, not ceremony.

## Testing strategy

Suites drive the app in process through `frameworks/testing/http`, which builds real `Request`
records and calls `Web.dispatch`. That covers routing, middleware, sessions, CSRF, validation,
authorisation and rendering without a socket, and keeps the whole 122-case suite under 30 seconds.

Two things are checked outside the suite:

* **Real sockets.** Servers are started with `por run` and exercised with `curl` — health, login,
  authenticated reads, redirects, OpenAPI. Results are recorded in the root README.
* **Cross-process durability.** CLIs and servers are started twice to confirm the second process
  sees the first one's writes, which is how the transaction defect was found.

## Error handling

| Layer | Mechanism |
| --- | --- |
| domain | `raise "message"` for rule violations, with a `conflict:` prefix when the caller should answer 409 |
| routes | `attempt … rescue e as Error` around operations that can fail, rendering a page or an envelope |
| middleware | translates `redirect:`, `forbidden:`, `auth:` and `API:` prefixes into responses |
| runtime | uncaught faults become 500s with a `server_error` envelope; the process keeps serving |

## Concurrency

There is none to speak of: `serve` handles one request at a time. Sessions and rate-limit counters
are process memory. The DB lock file prevents a second process from opening the same store. This is
a demonstration runtime, and the documentation says so rather than implying otherwise.
