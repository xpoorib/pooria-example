# POORIA developer toolkit (`poortool`)

One command name, twelve utilities — hashing, HMAC, base64, hex, UUIDs,
tokens, passwords, JSON formatting, CSV conversion, word counting, sequences
and date arithmetic. Every command is a thin wrapper over a framework module.

| | |
|---|---|
| Interface | CLI (no port) |
| Tests | `por test projects/cli-toolkit/tests` — 12 scenarios |

## Quick start

```bash
TOOL_ARGS="hash 'abc'"        por run projects/cli-toolkit/src/main.pooria
TOOL_ARGS="b64 encode hello"  por run projects/cli-toolkit/src/main.pooria
TOOL_ARGS="json pretty '{\"a\":1}'" por run projects/cli-toolkit/src/main.pooria
por run projects/cli-toolkit/src/main.pooria     # interactive prompt
```

## Commands

| Command | Example |
|---|---|
| `hash` | `hash 'abc'` → SHA-256 hex |
| `hmac` | `hmac 'payload' --key secret` |
| `b64` | `b64 encode hello` / `b64 decode aGVsbG8=` |
| `hex` | `hex 'AB'` → `4142` |
| `uuid` | `uuid` → v4 UUID |
| `token` | `token --bytes 16` → random hex |
| `password` | `password --length 24` → policy-compliant password |
| `json` | `json pretty '<json>'` / `json minify '<json>'` |
| `csv2json` | `csv2json 'name,city<newline>Ada,London'` |
| `wc` | `wc 'two words'` |
| `seq` | `seq --from 1 --to 9 --step 3` |
| `date` | `date 2026-01-31 --add 1` → `2026-02-01` |

## Tests

The suite checks published vectors (SHA-256 of `""` and `"abc"`, RFC 2104 HMAC),
base64 and hex round trips, UUID shape and uniqueness, password policy
compliance, JSON round trips, CSV header mapping, word counting, ascending and
descending sequences, month and year boundary arithmetic, and the exit-code
contract (`0` ok, `1` data error, `2` usage).

## Known limitations

* `b64` and `hex` treat text as bytes one character at a time: ASCII only, no
  UTF-8 multi-byte input.
* `csv2json` handles the simple case (no embedded commas or quotes).
* Commands read their arguments from `TOOL_ARGS` or stdin, because POORIA 0.1
  has no argv — see `docs/GAP-AUDIT.md`.
