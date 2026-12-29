# POORIA, as used in this repository

This is not a complete language specification — that lives in the toolchain's
`docs/language-spec.md`. It is the subset this repository exercises, with the rules that cost time
when you get them wrong. Everything below appears in real code here.

## Shape of a program

```pooria
use Strings.
use "../../../frameworks/web/html".

let greeting as Text be "hello".
fix LIMIT be 3.

function shout(text as Text) as Text
  return Strings.upper(text) + "!".
end

print(shout(greeting)).
```

* Statements end with a full stop `.`.
* `let` declares a mutable binding, `fix` a constant.
* `set x to value.` mutates; there is no `=` operator.
* Type annotations are optional when inference is unambiguous, and required for `Any` work.
* Functions are declared with `function name(params) as Type` and closed with `end`.

## Types

`Int`, `Num`, `Bool`, `Text`, `Void`, `Nil`, `Any`, `Func`, `Error`, `List[T]`, `Map[K, V]`, and
records:

```pooria
type Config {
  name as Text,
  port as Int,
  db_path as Text
}
```

The only implicit conversion is `Int → Num`. Everything else is explicit, which is why `Any` needs
`Conversion.expect_*` before use:

```pooria
let value as Any be JSON.parse(source).
let doc as Map[Any, Any] be Conversion.expect_map(value).
```

## Control flow

```pooria
if score > 90 then
  print("excellent").
else if score > 70 then
  print("good").
else
  print("try again").
end

while queue != [] do
  process(queue).
end

for i from 1 to 10 by 2 do
  print(i).
end

for item in items do
  print(to_text(item)).
end
```

`break`, `continue`, `return`, `raise` and `attempt … rescue e as Error … end` complete the set.

**Trap:** `else` on its own line followed by `if` parses as `else if`. That produces a confusing
`unexpected 'end'` far below the real mistake. Use a boolean flag, or `if not condition then`.

## Modules

```pooria
use JSON.                                   # standard library
use "../../../frameworks/orm/orm".          # local file, no extension
```

Two rules matter more than they look:

1. **A module's name is its filename.** `frameworks/api/api.pooria` provides `api.*`; renaming the
   file to `rest.pooria` and calling `api.router(...)` fails with `undefined name 'api'`.
2. **Definitions must precede use, and imports are not transitive.** Order functions so callees
   come first; declare every module you touch.

Module state is *per module instance*, and the same file reached through two different relative
paths yields two instances with separate state. Applications here therefore open the database
inside the module that reads it (`app.open_store(path)`), rather than in `main`.

## Working with dynamic data

```pooria
let event as Map[Any, Any] be orm.put(db, "events", {"name": "visit"}).
let name as Text be values.text_of(event, "name", "unknown").     # safe read with default
set event["seen"] to true.                                       # write a field
```

`frameworks/core/values.pooria` wraps the `Conversion.expect_*` calls so application code reads
like application code. Maps preserve insertion order; `Collections.keys` and `Collections` helpers
cover iteration, sorting and membership.

## Text

```pooria
Strings.split("a,b,c", ",")    Strings.join(parts, "-")
Strings.slice(text, 0, 10)     Strings.find(text, ".")      # -1 when absent
Strings.contains(t, s)         Strings.starts_with(t, s)
Strings.chr(65)                Strings.ord("A")
```

Indexes are code points. `for ch in text do` yields one-character `Text` values, not integers.

## Errors

```pooria
attempt
  let doc as Map[Any, Any] be Conversion.expect_map(JSON.parse(raw)).
  orm.put(db, "docs", doc).
rescue e as Error
  print("rejected: " + e.message).
end
```

A `raise` with a plain message becomes a fault; the Web and API frameworks translate well-known
prefixes (`API:`, `redirect:`, `forbidden:`, `auth:`) into responses. Anything else surfaces as a
500, which is why routes validate first and raise second.

## Things POORIA 0.1 does not have

No bitwise or shift operators, no `\uXXXX` escapes in strings, no process argv, no threads, no
async/await, no generics beyond `List`/`Map`. See [`GAP-AUDIT.md`](GAP-AUDIT.md) for the ones that
changed the design of the code here.
