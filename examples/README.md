# Examples

Four single-file programs that run without a database, a server or a test harness. They are the
quickest way to see POORIA syntax in action.

```bash
por run examples/hello.pooria
por run examples/collections.pooria
por run examples/validation.pooria
por run examples/json-and-files.pooria
```

| File | Shows |
| --- | --- |
| `hello.pooria` | functions, `fix` constants, loops, string building |
| `collections.pooria` | maps as counters, sorting keys, `values.count_by` |
| `validation.pooria` | declarative field rules, first-error reporting, password policy |
| `json-and-files.pooria` | JSON parse/stringify, temp files, reading them back |

`validation.pooria` and `collections.pooria` import the frameworks in this repository through
relative paths, which is why they must be run from the repository root. For the full applications,
see [`../projects`](../projects).
