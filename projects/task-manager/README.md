# POORIA tasks — command-line tracker

A task tracker with projects, priorities, due dates, overdue detection,
filters, JSON export and statistics, backed by the POORIA DB.

| | |
|---|---|
| Interface | CLI (no port) |
| Storage | `data/task-manager.db` |
| Tests | `por test projects/task-manager/tests` — 10 scenarios |

## Quick start

```bash
TASK_ARGS="seed"    por run projects/task-manager/src/main.pooria
TASK_ARGS="list --open" por run projects/task-manager/src/main.pooria
TASK_ARGS="add 'Write the release notes' --priority high --due 2026-01-20" \
  por run projects/task-manager/src/main.pooria
por run projects/task-manager/src/main.pooria      # interactive prompt
```

## Why the `TASK_ARGS` variable

POORIA 0.1 exposes no process argv beyond the script path (the toolchain's
own compatibility notes say so), so the CLI reads its argument vector from an
environment variable, or from stdin in interactive mode. Both are tokenised by
`cli.words`, which understands single and double quotes, so titles with spaces
survive. This is a documented runtime limitation, not a design preference —
see `docs/GAP-AUDIT.md`.

## Commands

| Command | Purpose |
|---|---|
| `add <title> [--priority] [--project] [--due] [--notes]` | create |
| `list [--open|--done] [--project P] [--priority P] [--overdue] [--json]` | filter |
| `done <id>` / `remove <id>` / `show <id>` | state changes and lookup |
| `stats` | totals, overdue and high-priority counters |
| `export` | whole store as JSON |
| `seed` | demo tasks (no-op when tasks exist) |

Exit codes: `0` success, `1` data error, `2` usage error.

## Tests

Quote-aware tokenising, default fields, flag handling, validation failures,
completion and removal with unknown ids, filter combinations, summary
arithmetic, JSON export parseability, usage exit codes and idempotent seeding.

## Known limitations

* Ids are per-database integers assigned from a counter document; deleting the
  counter resets numbering.
* No recurring tasks, reminders or notifications.
* Sorting is by id only; due-date ordering is done by the `--overdue` filter
  and the human eye.
