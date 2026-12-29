# Contributing

Thanks for taking the time to improve these examples. This repository exists to show POORIA
being used for real work, so the bar is "the code runs, the tests pass, and the limitations
are written down".

## Ground rules

1. **Application logic is POORIA.** No Python, JavaScript, TypeScript, PHP, Java, C#, Go, Rust
   or C belongs in `frameworks/` or `projects/`. HTML, CSS, JSON, SQL and YAML are fine as data
   or CI configuration.
2. **No placeholders.** A feature either works and has a test, or it is described as planned in
   the project README. `TODO` is not an implementation.
3. **No faked results.** Do not skip a failing test, relax an assertion to make it pass, or
   write a README line about behaviour you have not run.
4. **Twelve different applications, not twelve CRUD clones.** New projects must bring a
   genuinely different problem domain or technique.

## Development setup

```bash
git clone https://github.com/xpoorib/pooria-language /tmp/pooria-language
cd /tmp/pooria-language && make -j4 && export PATH="$PWD:$PATH"
por version      # expect pooria 0.1.0 or newer

cd /path/to/pooria-example
./tests/run-all.sh
```

## The checks a change must pass

```bash
# 1. every module still parses and type-checks
find frameworks projects -name '*.pooria' -print0 | xargs -0 -n1 por check

# 2. the full suite
./tests/run-all.sh

# 3. formatting (the compiler ships a formatter)
por fmt --check projects/<changed-project>/src
```

`por check` reports a bounded number of errors and then cascades, so fix the first real error and
re-run rather than chasing the tail. Definitions must appear before their first use: POORIA does
not reliably support forward references, and module state is per module instance.

## Style

* Four spaces, statements end with a full stop, `let` for values and `fix` for constants.
* Functions are ordered so that callees come before callers.
* One module, one responsibility: `domain` holds rules, `app` holds routes, `main` holds wiring.
* Pass primitives (`Text`, `Int`, `Bool`, `Map`) across module boundaries, not framework records.
* Every project keeps a README with quick start, design notes and a limitations section.

## Commit messages

`area: imperative summary` — for example `frameworks/api: document templated OpenAPI paths`.
Body text explains *why*; the diff explains what.

## Adding a project

1. `ports/`, database path and demo accounts are documented in the new project's README.
2. Add a `pooria.json`, a `pooria.lock`, a README and a test suite.
3. Register the suite in `tests/run-all.sh` (the runner discovers `projects/*/tests`).
4. Update the project table in the root README and the roadmap in `docs/GAP-AUDIT.md` if a
   language gap was involved.

## Reporting bugs and language gaps

Runtime and compiler issues belong upstream at
[xpoorib/pooria-language](https://github.com/xpoorib/pooria-language). If you hit one while
writing an example, add a reproduction to `docs/GAP-AUDIT.md` and link the upstream issue.
