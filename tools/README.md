# Tools

Two shell helpers used while building and reviewing this repository. They are the only shell scripts
that touch source files, and neither is needed to run an application.

| Script | Purpose |
| --- | --- |
| `check-all.sh` | `por check` on every framework module, project entry point and example |
| `inventory.sh` | file/line counts per area, to keep README numbers truthful |

```bash
POR=/path/to/por ./tools/check-all.sh
./tools/inventory.sh
```

Both honour `POR` so they work without the toolchain on `PATH`. They exit non-zero on failure and
are safe to run repeatedly.
