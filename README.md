# POORIA Examples

**A working ecosystem written in [POORIA](https://github.com/xpoorib/pooria-language)** — nine native
frameworks and twelve independent applications, all of it in `.pooria` source files,
all of it executed by the real POORIA compiler and bytecode VM.

POORIA is a small statically typed language with a C11 compiler, a verifier, a stack VM and a
mark-sweep collector. Every application in this repository is written in it: no Python, JavaScript,
TypeScript, PHP, Java, C#, Go, Rust or C glue holds any application logic. HTML, CSS, JSON, SQL and
YAML appear only as data and build configuration, which is what they are.

**[English]** · **[65 Pooria files · 20 framework modules · 12 applications · 122 test cases]**

---

## Verified status

Everything stated below was executed in this checkout on 2026-12-29 against
`pooria 0.1.0`, built from source.

| Claim | Result |
| --- | --- |
| `por test projects/<name>/tests` for all 12 projects | 12 / 12 suites pass, 0 failures, 122 test cases |
| `por check` on every framework module and project entry point | clean (see `docs/GAP-AUDIT.md` for the two runtime defects found) |
| Real HTTP servers | rest-api, cms and analytics exercised over TCP sockets with `curl` |
| Database | POORIA DB store with migrations, indexes and a page-checksum integrity check |
| OpenAPI | generated at `/openapi.json` with browsable `/api/docs` |
| GitHub Linguist recognition | **not claimed** — see [Linguist status](#linguist-status) |

Badges are deliberately plain text: adding shields.io images would claim a CI service this
repository does not use yet. The one workflow that ships here runs the suite on GitHub Actions.

---

## What is inside

```
frameworks/          9 native POORIA frameworks (20 modules, ~4.4k lines)
  core/              values, random
  validation/        declarative field validation + password policy
  auth/              sha256, hmac, password (PBKDF2), token (HS256 JWS), rbac, sessions, guard
  orm/               document store, query planning, schemas and migrations
  web/               HTML builders, cookie sessions with CSRF
  api/               JSON router, pagination, rate limiting, OpenAPI, error envelopes
  cli/               argument parsing, tables, quotes, dispatch
  testing/           assertion suite and a browser-shaped HTTP client
  stack/             configuration, logging, graceful shutdown, app bootstrap
projects/            12 independent applications (see the table below)
examples/            small single-file language tours
docs/                getting started, language overview, frameworks, database, API,
                     architecture, gap audit, Linguist submission material
tests/               suite runner across every project
tools/               helper scripts (test runner, source inventory)
.github/             CI workflow, issue templates, pull request template
```

## The twelve applications

Each project is independent: its own `pooria.json`, its own database, its own tests, its own README
with quick-start, design notes and honest limitations.

| Project | Port | What makes it different |
| --- | --- | --- |
| [`rest-api`](projects/rest-api) | 8099 | JSON API: JWT scopes, pagination, filters, stats, audit, OpenAPI |
| [`cms`](projects/cms) | 8081 | Server-rendered CMS: sessions, CSRF, revisions, publish workflow |
| [`blog`](projects/blog) | 8082 | Multi-author blog: search, moderated comments, RSS |
| [`url-shortener`](projects/url-shortener) | 8083 | Redirects, click analytics, dashboard, API + HTML in one app |
| [`ecommerce`](projects/ecommerce) | 8084 | Storefront: cart, discounts, stock reservation, order desk |
| [`authentication`](projects/authentication) | 8085 | Identity service: lockout, refresh rotation, password change |
| [`task-manager`](projects/task-manager) | – | CLI tracker: projects, priorities, due dates, JSON export |
| [`database-manager`](projects/database-manager) | 8086 | DB console: browse, edit JSON, integrity, backup/restore |
| [`cli-toolkit`](projects/cli-toolkit) | – | Twelve developer utilities over one command |
| [`forum`](projects/forum) | 8087 | Threads, replies, one-vote scoring, pinning, locking |
| [`file-manager`](projects/file-manager) | 8088 | Chunked file storage, quotas, sharing, audit trail |
| [`analytics`](projects/analytics) | 8089 | Event ingestion, funnels, CSV export, SVG dashboard |

## Quick start

```bash
git clone https://github.com/xpoorib/pooria-language /tmp/pooria-language
cd /tmp/pooria-language && make -j4 && export PATH="$PWD:$PATH"
por version    # pooria 0.1.0

cd /path/to/pooria-example
por run projects/rest-api/src/main.pooria         # API on :8099
por test projects/rest-api/tests                  # 13 assertions
./tests/run-all.sh                                # every suite, one summary
```

Every server binds `0.0.0.0` and writes its database under `./data/`, so start it from the
repository root. Demo credentials are `admin@example.com` / `PooriaDemo2026` unless a project
README says otherwise.

## How a project is put together

```pooria
# projects/rest-api/src/main.pooria (abridged)
use "../../../frameworks/stack/bootstrap".
use "domain".
use "app".

let cfg be bootstrap.config({"name": "Inventory API", "port": 8099, "db_path": "./data/rest-api.db"}).
let db be bootstrap.open_db(cfg).
let applied be domain.migrate(db).          # schema.migrate records each migration
if domain.seed(db) then
  print("[seed] demo devices installed").
end
bootstrap.serve(app.build(db, cfg.secret, true), cfg, "API: " + cfg.base_url).
```

Frameworks do the repetitive work, so application code stays about the domain:

```pooria
api.get(r, "/api/v1/devices", "List devices", "devices:read", function(req as Request) as Map[Any, Any]
  let rows as List[Any] be orm.all(db, "devices").
  return api.list_response(req, rows, ["name", "site", "status"]).
end).
```

## Frameworks, briefly

| Framework | Highlights |
| --- | --- |
| **Web** | route patterns with `:params`, middleware chain, static files, HTML builders with escaping, cookie helpers |
| **API** | JSON envelope (`data`/`error`), pagination meta, filter/sort/search, per-client rate limits, OpenAPI 3, JSON 404 fallback |
| **Database** | POORIA DB store: 4 KB pages, WAL, index file, migrations, checkpoints |
| **ORM** | documents with ids and timestamps, `find_by`, `update`, `remove`, transactions (with a documented caveat), schema definitions |
| **Auth** | SHA-256, HMAC, PBKDF2 passwords, HS256 JWS tokens, RBAC expansion, guard middleware, cookie sessions, CSRF |
| **Validation** | declarative rules (`required`, `type`, `min_len`, `email`, `slug`, `date`, `one_of`, password policy) with first-error reporting |
| **CLI** | flags, positionals, quote-aware tokenising, aligned tables, usage text, dispatch with exit codes |
| **Testing** | `testkit` assertions, plus an HTTP client that drives apps in-process including CSRF and cookies |
| **Stack** | config from env with defaults, directory setup, DB lifecycle, startup banner, graceful shutdown |

Read [`docs/frameworks.md`](docs/frameworks.md) for signatures and
[`docs/architecture.md`](docs/architecture.md) for how the layers fit.

## Documentation

| Document | Purpose |
| --- | --- |
| [`docs/getting-started.md`](docs/getting-started.md) | install the toolchain, run a project, run the tests |
| [`docs/language-overview.md`](docs/language-overview.md) | POORIA syntax as this repository actually uses it |
| [`docs/frameworks.md`](docs/frameworks.md) | every framework module, function by function |
| [`docs/database.md`](docs/database.md) | the DB store, migrations, durability and its limits |
| [`docs/api.md`](docs/api.md) | envelope, pagination, errors, auth, rate limiting |
| [`docs/architecture.md`](docs/architecture.md) | layering, request lifecycle, module rules |
| [`docs/GAP-AUDIT.md`](docs/GAP-AUDIT.md) | every language/runtime gap met, with reproductions |
| [`docs/linguist-submission.md`](docs/linguist-submission.md) | Linguist material and submission process |

## Linguist status

**GitHub Linguist does not recognise POORIA today, and this repository does not claim that it
does.** GitHub's rules require the grammar to live in the language's own repository and, for a
new language to be indexed, roughly 2000 files using it. This repository has 65 `.pooria` files,
which is far below that bar, and it is an examples repository rather than the compiler's home.

What ships here is the material needed *when* the bar is met: a valid Linguist language
definition, a TextMate grammar, and a step-by-step submission guide —
[`linguist/`](linguist) and [`docs/linguist-submission.md`](docs/linguist-submission.md).
No files were created or renamed to inflate statistics.

## Limitations, stated plainly

* **No argv.** POORIA 0.1 exposes no process arguments beyond the script path, so the CLI
  applications read their command line from an environment variable or stdin
  (`docs/GAP-AUDIT.md`, finding 1).
* **Transactions are not durable.** A DB transaction commits, but records written *after* it are
  lost when the process restarts. The ORM's `transaction` helper is therefore used nowhere in the
  applications; migrations and checkout perform explicit ordered writes instead
  (`docs/GAP-AUDIT.md`, finding 2, with a 15-line reproduction).
* **Module state is per module instance.** The same file reached through two different `use`
  chains yields two module instances with separate state; applications open the database inside
  the module that will read it so a single graph owns it.
* **Slow crypto.** Interpreted SHA-256 costs about 2 ms per block, so PBKDF2 iteration counts are
  low (16–24) and this is not a production password store.
* **No argv, no threads, no async.** Servers are single-threaded; concurrency is not claimed.
* **Text-only file storage** in the file manager: the DB caps a record at ~3.4 KB, so contents are
  chunked at 2 KB and binary uploads are not supported.

## Contributing

Issues and pull requests are welcome; see [`CONTRIBUTING.md`](CONTRIBUTING.md) for the checks a
change must pass and [`SECURITY.md`](SECURITY.md) for reporting vulnerabilities.

## License

MIT — see [`LICENSE`](LICENSE).
