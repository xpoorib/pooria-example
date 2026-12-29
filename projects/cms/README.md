# POORIA CMS

A server-rendered content management system: sessions with CSRF protection,
role-scoped editing, a draft→published workflow, revision history, categories,
tag lists and a moderation-free public site.

| | |
|---|---|
| Port | `8081` |
| Tests | `por test projects/cms/tests` — 9 scenarios |

## Quick start

```bash
por run projects/cms/src/main.pooria
open http://localhost:8081/            # public site
open http://localhost:8081/admin       # editorial area
```

Accounts (password `PooriaDemo2026`):

| Account | Scopes | Can do |
|---|---|---|
| `admin@example.com` | `cms:read cms:write cms:publish cms:admin` | everything |
| `editor@example.com` | `cms:read cms:write` | write drafts, no publishing |
| `viewer@example.com` | `cms:read` | read the admin lists |

## What it demonstrates

* Cookie sessions (`pooria_sid`) with HttpOnly + SameSite=Lax and an 8 hour TTL.
* A CSRF token stored in the session and required on every form POST.
* Scope checks that return a 403 page naming the missing scope.
* Slug generation with collision suffixes, and a revision row on every save.
* Publishing restricted to `cms:publish`, with an audit of who published what.

## Data model

`users`, `posts` (title, slug, body, category, tags, status), `categories`,
`revisions` (post id, body snapshot, editor) and `drafts` are stored in
`data/cms.db`. Tags are stored as a list field and rendered as links.

## Tests

```bash
por test projects/cms/tests
```

Covers: public visibility, session login, bad password, CSRF rejection,
publishing permission, revision creation, validation messages and slug
uniqueness.

## Known limitations

* There is no rich-text editing: bodies are plain text rendered with `nl2br`.
* Revisions are append-only; there is no UI to diff or restore one (the data
  is there, the view is not).
* Uploads are not supported; the CMS stores text only.
