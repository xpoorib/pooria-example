# Test runner

`run-all.sh` discovers `projects/*/tests`, runs each suite with `por test`, prints one line per
project and exits non-zero if anything fails.

```bash
./tests/run-all.sh              # every suite (12 projects, 122 cases)
./tests/run-all.sh cms forum    # a subset
POR=/opt/pooria/por ./tests/run-all.sh
```

Current result in this checkout: **12 passed, 0 failed**.

Suites live next to the code they exercise, in `projects/<name>/tests/`, because a test that cannot
see its project's `src/` through a relative `use` is not a test you can run.
