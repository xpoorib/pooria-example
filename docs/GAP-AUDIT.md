# Gap audit

What the language and runtime could not do, what that cost, and what was done instead. Every entry
was hit while building this repository against `pooria 0.1.0`; every reproduction below was executed
in this checkout on 2026-12-29.

Severity: **blocker** (changed a design), **workaround** (cost time), **rough edge** (surprising but
harmless).

---

## 1. No process arguments — blocker

`por run file.pooria` exposes the script path only; the toolchain's own
`FRAMEWORK_COMPATIBILITY.md` says "no argv access beyond the script path". A CLI cannot read
`por run app.pooria add "write docs"`.

**Workaround.** `cli.dispatch(app, env_name, prompt)` runs one command line from an environment
variable, or enters an interactive loop reading stdin. `cli.words` tokenises with single and double
quotes so titles survive.

```bash
TASK_ARGS="add 'Write the docs' --priority high" por run projects/task-manager/src/main.pooria
TOOL_ARGS="hash 'abc'" por run projects/cli-toolkit/src/main.pooria
```

**Cost.** CLIs are less conventional to invoke, and shell completion is impossible. Documented in
both CLI READMEs; upstream fix: an `args()` native or a `por run --` passthrough.

## 2. Transactions are not durable — blocker

`DB.commit` writes the transaction's pages but leaves the page allocator behind, so records written
*after* any transaction disappear when the process restarts. The index still lists them, which makes
the failure look like data corruption.

Reproduction (15 lines, no frameworks):

```pooria
use DB.
use "../../frameworks/orm/orm".
let db be DB.open("./t.db").
orm.put(db, "t", {"name": "before"}).
orm.transaction(db, function() as Any
  orm.put(db, "t", {"name": "inside"}).
  return nil.
end).
orm.put(db, "t", {"name": "after"}).
print("in-process: " + to_text(len(orm.all(db, "t")))).   # 3
DB.close(db).
```

Second process:

```
reopen all: 2   ids: 3      # "after" is unreadable, the index still counts it
```

**Workaround.** Migrations write directly and record themselves immediately; checkout validates,
decrements, then inserts in an explicit order. No project relies on `transaction` for correctness.
Documented in `docs/database.md` and in the ecommerce README, including the crash window.

## 3. Module state and record types are per module instance — blocker

The same file reached through two different `use` chains yields two module instances with separate
state, and record types do not unify across them.

Observed twice:

* `app.build(cfg, db)` failed with `argument 1 of 'build': expected Config, got Config`.
* A CLI opened its database through `bootstrap.open_db` (graph A) while the application read it
  through its own `orm` (graph B); `orm.count` in A returned 5 and `app.all_tasks` in B returned 0
  for the same file in the same process.

**Workaround.** Pass primitives (`Text`, `Int`, `Bool`, `Map[Any, Any]`) across module boundaries and
open the store inside the module that reads it (`app.open_store(path)`). Public signatures are
`build(db, secret, log)`, never `build(cfg, db)`.

## 4. Interpreted SHA-256 makes password hashing slow — workaround

`frameworks/auth/sha256` is pure POORIA. Measured: SHA-256 ≈ 2 ms, HMAC ≈ 8 ms, PBKDF2 ≈ 9 ms per
iteration. A production 600 000-iteration count would take ~90 minutes.

**Workaround.** PBKDF2 iterations are 16–24 in the demo data and the authentication service. This is
stated in `SECURITY.md`, in the auth README and in the root README. Any deployment needs a native
implementation.

## 5. No bitwise or shift operators — workaround

SHA-256 and HMAC need XOR, AND, rotations and shifts. `&` is a lex error; there is no `^` or `<<`.

**Workaround.** XOR via a 256-entry nibble table plus a halving decomposition; AND via
`(a + b - (a ^ b)) / 2`; rotations via multiply/divide by powers of two. Correct and tested against
published vectors, roughly an order of magnitude slower than a native shift. Randomness comes from
`/dev/urandom` through `Binary`, with a documented fallback.

## 6. `else` followed by `if` parses as `else if` — rough edge

```pooria
if a then
  do_a().
else
  if b then      # parsed as `else if b then`
    do_b().
  end
end
```

The result is a confusing `unexpected 'end' at top level` far from the real line.

**Workaround.** A boolean flag, or `if not condition then`. Called out in `docs/language-overview.md`
and checked for with a script while building (`else` on its own line followed by `if`).

## 7. A statement terminator must follow a closing quote — rough edge

`return "Quantity must be at least 1."` fails with `expected '.' after return`: the period inside the
string does not terminate the statement.

**Workaround.** `return "Quantity must be at least 1".` — keep punctuation out of the final string
literal or put the terminator outside it.

## 8. A DB record is capped at roughly 3.4 KB — workaround

Large text cannot be stored in one document.

**Workaround.** `projects/file-manager` writes 2 KB chunks into a `chunks` collection with an index
field, sorts them on read, and deletes them with the file. Binary uploads are not supported at all,
and the README says so.

## 9. No `\uXXXX` escapes and no string interpolation — rough edge

Unicode escapes produce a misleading `unterminated string literal`. Strings concatenate with `+`.

**Workaround.** UTF-8 text is written literally (the templates here are ASCII), and helper functions
compose strings instead of interpolating them.

## 10. `Collections.sort` cannot compare record lists — workaround

Sorting a list of maps raises a type error.

**Workaround.** `query.sort_by(docs, field, descending)` compares a single field and handles numbers,
text and booleans; where order mattered and the field was absent (task ids), an insertion sort is
written out.

## 11. `transaction()` returns `Any` — rough cause of noise

Not a defect, but it forces `let result as Any be …` plus `Conversion.expect_map`, which is why the
ORM wraps it and why application code rarely calls it directly.

## 12. `Web.dispatch` returns its own 404 without middleware — design trade-off

Unknown paths never reach middleware, so an API cannot translate them into its envelope.

**Workaround.** `api.fallback(r, "/api", 3)` registers explicit depth-1..3 catch-alls returning the
JSON envelope. Consequence, documented in `docs/api.md`: a wrong method on a known path yields that
404 instead of a 405.

## 13. `Strings.slice` silently returns empty text on a reversed range — rough edge

`Strings.slice(text, start, end)` does not fault when `end < start`; it returns `""`. Combined with
two independent `random.int_below` draws this produced a password generator that lost its digit
class about half the time, and a test that failed roughly one run in eight.

```pooria
Strings.slice("abcdefgh", 5, 3).   # "" — no error, no warning
```

**Workaround.** Draw one index and pass `at, at + 1`. The CLI toolkit's generator now does that, and
its test checks fifty draws against every character class instead of asserting one lucky sample —
see the `cli-toolkit` fix in this repository's history.

---

## What this audit does not claim

* No language feature was invented for these documents: every signature quoted here is in the code
  under `frameworks/` or the toolchain's `lib/`.
* No workaround is described as a fix. Where behaviour is wrong (finding 2) the READMEs say so and
  the reproduction is in this file.
* Nothing here was reported to upstream yet; each finding is phrased so it can become an issue
  verbatim.

## Upstream issue drafts

| # | Title |
| --- | --- |
| 1 | `por`: expose process arguments to the running program |
| 2 | `DB`: committing a transaction makes subsequent writes non-durable |
| 3 | Modules: importing one file through two paths yields two instances and incompatible types |
| 4 | Lexer: `else` on its own line followed by `if` silently parses as `else if` |
| 5 | Lexer: require the statement terminator outside string literals, or accept a trailing `.` |
| 6 | `DB`: document and raise on records above the ~3.4 KB page budget |
