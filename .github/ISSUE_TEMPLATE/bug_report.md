---
name: Bug report
about: Something in an example, framework or doc does not behave as described
labels: ["bug"]
---

## What happened

<!-- The behaviour you saw, with the command you ran. -->

## What you expected

<!-- The behaviour the README or doc promises. -->

## Reproduction

```bash
por version
por run projects/…
# or: por test projects/…/tests
```

Minimal `.pooria` snippet if the bug is in a framework module:

```pooria
# code
```

## Environment

| | |
| --- | --- |
| `por version` | |
| OS / architecture | |
| Project and file | |

## Checks

- [ ] I ran `por check` on the file and included the first error, not the cascade
- [ ] I looked for the behaviour in `docs/GAP-AUDIT.md` (runtime gaps are documented there)
- [ ] This is about an example or framework here, not the compiler itself (report those upstream)
