# GitHub Linguist: current status and submission material

## Status: not recognised, and not claimed

GitHub does not recognise POORIA today. This repository does **not** claim language badge support,
does not claim syntax highlighting on GitHub, and does not contain files created to influence
statistics.

Two independent blockers exist:

1. **Location.** Linguist's contribution rules require a language's grammar and definition to live
   in the repository that *is* the language's home. For POORIA that is
   `xpoorib/pooria-language`, not this examples repository.
2. **Volume.** New languages are expected to have a substantial body of real code before they are
   indexed — the documented bar is on the order of 2000 files using the language. This repository
   contains 65 `.pooria` files.

Neither is something a README can wish away. What follows is the material that will be needed when
the bar is met.

## Files in this repository

| File | Purpose |
| --- | --- |
| [`linguist/languages.yml`](../linguist/languages.yml) | ready-to-merge `POORIA:` entry |
| [`linguist/pooria.tmLanguage.json`](../linguist/pooria.tmLanguage.json) | TextMate grammar, scope `source.poria` |

Facts baked into the entry, each verified against the toolchain in this checkout:

* The canonical extension is `.pooria`. `.por` is already registered to Portugol, which is why
  POORIA does not use it — verified against Linguist's `languages.yml`.
* POORIA is a programming language: source compiles to `.pbc` bytecode, is verified, and runs on a
  stack VM with a mark-sweep collector.
* Scope `source.poria` is used consistently in the grammar, matching `tm_scope`.
* `language_id: 1000001` is a placeholder in the unallocated range; the real id is assigned by
  GitHub when the entry is merged.

## Verification performed here

```bash
python3 -c "import json,sys; json.load(open('linguist/pooria.tmLanguage.json')); print('valid JSON')"
# grammar structure: patterns + repository keys present, scopeName source.poria
```

The grammar was checked for these constructs, all of which appear in this repository's code:
`#` comments, double-quoted strings with escapes, `let`/`fix`/`set`, `function`/`type`
declarations, `if then else end`, `while do end`, `for … from … to … by … do end`,
`attempt/rescue/raise`, `use Module.` and `use "path".`, numeric literals, and the type names
`Int Num Bool Text Void Nil Any Func Error List Map`.

## The submission process, step by step

1. **Move the material.** Copy `languages.yml`'s entry into
   `lib/linguist/languages.yml` in a fork of `github-linguist/linguist`, keeping alphabetical order
   (between `PogoScript` and `Pony`, depending on the current file).
2. **Add the grammar** at `vendor/grammars/pooria/` as a git submodule pointing at the repository
   that owns it, or add the grammar to the language's own repository and reference it there.
3. **Add samples** under `samples/POORIA/` — real files with file names ending in `.pooria`. Good
   candidates from this repository: `projects/rest-api/src/app.pooria`,
   `frameworks/auth/token.pooria`, `projects/analytics/src/app.pooria`.
4. **Validate locally**:
   ```bash
   bundle install
   bundle exec rake samples      # or: script/validate-grammar
   bundle exec rspec
   ```
5. **Open the pull request** using Linguist's new-language template: language name, type, extension,
   grammar repository URL, sample provenance, a short justification, and a link to the compiler.
6. **Expect review.** Maintainers may ask for the grammar to be hosted in the language repository,
   for sample licences to be recorded, or for evidence that the volume bar is met. Answer with
   facts; do not inflate the corpus.

## What will change in this repository afterwards

Nothing in the source. When Linguist merges the entry, the only edits are in documentation: the
status paragraph in the root README and this page. Until then, `linguist-language=POORIA` overrides
and editor grammars (VS Code, Sublime, Helix) can be pointed at
`linguist/pooria.tmLanguage.json`, which is exactly what that file is for.

## Honest summary

| Question | Answer |
| --- | --- |
| Is POORIA in Linguist? | No. |
| Does this repository claim it is? | No. |
| Is the definition valid and ready? | Yes — validated JSON, entry matches the real extension and file type. |
| What is missing? | The material living in the language's repository, and roughly 2000 real files. |
| Were files created to reach that number? | No. |
