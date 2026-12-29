# Pull request

## What this changes

<!-- One paragraph. Which project or framework, and why. -->

## Type

- [ ] New example or project
- [ ] Framework capability or fix
- [ ] Documentation
- [ ] Tooling / CI

## Verification

Paste the actual output — not a description of it.

```text
$ por check <file>
$ por test projects/<name>/tests
$ ./tests/run-all.sh
```

- [ ] `./tools/check-all.sh` reports `0 failure(s)`
- [ ] `./tests/run-all.sh` reports `0 failed`
- [ ] No test was skipped, weakened or deleted to make this pass
- [ ] Any new limitation is written in the project README and in `docs/GAP-AUDIT.md`

## Design notes

<!-- Anything a reviewer should know: module boundaries, storage decisions, trade-offs. -->

## Limitations

<!-- What this does not do yet. "Nothing" is rarely the honest answer. -->

## Checklist

- [ ] Application logic is POORIA (no foreign-language code)
- [ ] No placeholders, TODOs or stubs presented as features
- [ ] No secrets, tokens or real credentials committed
- [ ] README and docs updated for user-visible changes
