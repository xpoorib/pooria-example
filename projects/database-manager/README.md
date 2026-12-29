# POORIA DB console

A browser console for a POORIA DB store: browse collections, insert and edit
documents as JSON, delete them, run the page integrity check and export or
restore a logical backup.

| | |
|---|---|
| Port | `8086` |
| Login | `operator@example.com` / `PooriaDemo2026` |
| Tests | `por test projects/database-manager/tests` — 10 scenarios |

## Quick start

```bash
por run projects/database-manager/src/main.pooria
open http://localhost:8086/
```

## Features

* Collection inventory with document counts.
* Per-collection listing with free-text search.
* Insert and edit documents as JSON; malformed JSON is rejected before any
  write, and the store is left untouched.
* `/integrity` runs the DB page checksum verification and reports good/bad
  page counts.
* `/export.json` downloads every collection as one JSON document.
* `/import` restores that document; documents keep their ids, so importing
  twice overwrites instead of duplicating.

## Tests

Session requirement, collection listing, document listing and search, unknown
collection 404, JSON insert, malformed JSON rejection, edit and delete,
integrity verdict, export/import round trip and backup validity.

## Known limitations

* The collection list is fixed in code (`customers`, `invoices`, `notes`);
  there is no "create collection" action because collections are created by
  migrations rather than by data.
* No query language: filtering is free-text search over selected fields.
* Editing a document replaces it wholesale; there is no field-level diff.
* Large stores are exported in one JSON document, which is fine for demos and
  not for gigabytes.
