# POORIA Drive — file manager

A small personal drive that stores text files in the POORIA DB with per-user
quotas, owner checks, public sharing, download headers, deletion and an audit
trail.

| | |
|---|---|
| Port | `8088` |
| Tests | `por test projects/file-manager/tests` — 10 scenarios |

## Quick start

```bash
por run projects/file-manager/src/main.pooria
open http://localhost:8088/
```

Accounts (password `PooriaDemo2026`): `admin@example.com` (`files:admin`),
`member@example.com` and `other@example.com` (`files:read`, `files:write`).

## How storage works

A POORIA DB record must stay under ~3.4 KB, so file contents are split into
2 KB chunks in a `chunks` collection and reassembled on download. Metadata
(name, size, mime, owner, visibility) lives in `files`. Deleting a file removes
its chunks too.

## Rules

* Names are validated: no `/`, no `\`, no `..`, no leading dot — a traversal
  attempt is refused before storage.
* Quota is 64 KB per account, computed from the sum of stored sizes.
* Private files are only readable by their owner (admins can read anything);
  sharing flips the `public` flag and lets any signed-in member download.
* Downloads carry a `content-type` derived from the extension and an inline
  `content-disposition` with the original name.
* Every upload, download, share and delete is appended to `audit`, and each
  account only sees its own events.

## Tests

Session requirement, list visibility, upload metadata and audit entries,
traversal refusal, quota enforcement across three uploads, private-read
denial, sharing, download headers, delete permissions and the activity page.

## Known limitations

* Text files only: there is no binary upload path, and multipart/form-data is
  not parsed.
* No folders, versions or sharing links with expiry.
* Downloads are logged, which means a busy drive grows the audit collection
  without bound.
