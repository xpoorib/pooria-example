# Getting started

This walkthrough takes a clean machine to "a POORIA web application answering requests" and then
to "the whole test suite green". Budget ten minutes, most of it compiling the toolchain.

## 1. Build the toolchain

POORIA is implemented in C11. The compiler, verifier and VM are one binary, `por`.

```bash
git clone https://github.com/xpoorib/pooria-language /tmp/pooria-language
cd /tmp/pooria-language
make -j4
export PATH="$PWD:$PATH"     # add this to your shell profile
por version
```

Expected output:

```
pooria 0.1.0
```

Requirements: a C11 compiler, `make`, and `python3` for the toolchain's own helper scripts. No
network access is needed after cloning.

## 2. Get the examples

```bash
git clone <this repository> pooria-example
cd pooria-example
ls
# frameworks  projects  docs  examples  tests  tools
```

## 3. Run something

```bash
por run projects/rest-api/src/main.pooria
```

```
[boot] POORIA Device Inventory API listening on 0.0.0.0:8099
```

In a second shell:

```bash
curl -s localhost:8099/healthz
curl -s -X POST localhost:8099/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"admin@example.com","password":"PooriaDemo2026"}'
```

The login response carries a JWT. Use it for the authenticated endpoints:

```bash
TOKEN=...   # from the response above
curl -s localhost:8099/api/v1/devices -H "authorization: Bearer $TOKEN"
```

Stop the server with Ctrl-C. Databases live in `./data/`, relative to the directory you started
`por` in — start from the repository root, or set `DB_PATH`.

## 4. Run the tests

One project:

```bash
por test projects/rest-api/tests
```

```
PASS  projects/rest-api/tests/api_test.pooria (2652ms)
1 passed, 0 failed  ·  1 file  ·  2652ms
```

Everything:

```bash
./tests/run-all.sh
```

The runner discovers `projects/*/tests`, runs each suite, and prints one line per project plus a
summary. It exits non-zero if any suite fails, so it is also what CI calls.

## 5. Try a server-rendered app

```bash
por run projects/cms/src/main.pooria
```

Open <http://localhost:8081/> for the public site and <http://localhost:8081/admin> for the
editorial area (`admin@example.com` / `PooriaDemo2026`). The CMS shows the session cookie, CSRF
token and scope checks working together.

## 6. Try a command-line tool

POORIA 0.1 has no process arguments beyond the script path, so the CLIs read a variable:

```bash
TASK_ARGS="seed"     por run projects/task-manager/src/main.pooria
TASK_ARGS="list --open" por run projects/task-manager/src/main.pooria
```

Running without the variable opens an interactive prompt — type one command per line, blank line
to quit. See `docs/GAP-AUDIT.md`, finding 1, for why.

## 7. Where to go next

| If you want to… | Read |
| --- | --- |
| understand the syntax actually used here | [`language-overview.md`](language-overview.md) |
| use the frameworks | [`frameworks.md`](frameworks.md) |
| store data correctly | [`database.md`](database.md) |
| build a JSON API | [`api.md`](api.md) |
| see how a project is layered | [`architecture.md`](architecture.md) |
| know what the runtime cannot do | [`GAP-AUDIT.md`](GAP-AUDIT.md) |

## Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| `cannot load module "../../frameworks/orm/orm"` | You ran a file from a directory whose relative imports do not resolve; run the project's `src/main.pooria` from the repository root, or fix the `use` path. |
| Server answers oddly after a restart | A stale process may still hold the port. `pkill -x por` stops it. |
| Login succeeds but the next request is anonymous | Sessions live in process memory: a restart logs everyone out. Sign in again. |
| `transaction already open` | A previous `DB.begin` was not committed; POORIA 0.1 has no automatic rollback on early return. |
| `unexpected 'end' at top level` | Usually `else` immediately followed by `if` on the next line, which parses as `else if`. Restructure with a flag or `if not`. |
