# POORIA Notes — multi-author blog

A blog with published/draft states, search, anonymous comments held for
moderation, moderator approval, and an RSS 2.0 feed generated from the same
records.

| | |
|---|---|
| Port | `8082` |
| Tests | `por test projects/blog/tests` — 9 scenarios |

## Quick start

```bash
por run projects/blog/src/main.pooria
open http://localhost:8082/          # posts + search
open http://localhost:8082/feed.xml  # RSS
open http://localhost:8082/moderate  # moderation queue
```

Accounts (password `PooriaDemo2026`): `author@example.com` (`blog:read`,
`blog:write`) and `moderator@example.com` (`blog:read`, `blog:moderate`).

## Features

* Search across title, body and author, ranked by term hits.
* Comments from anonymous readers are stored as `pending`; a moderator
  approves or rejects them, and a second decision on the same comment is
  refused (the queue is a state machine).
* Drafts are invisible: not on the index, not by slug, not in the feed.
* The RSS feed escapes markup and uses the configured base URL for links.

## Endpoints

| Method | Path | Notes |
|---|---|---|
| GET | `/` | index, `?q=` search |
| GET | `/posts/:slug` | post + approved comments |
| POST | `/posts/:slug/comments` | anonymous, validated, queued |
| GET | `/feed.xml` | RSS 2.0 |
| GET | `/moderate` | moderator queue |
| POST | `/moderate/:id/approve` | approve |
| POST | `/moderate/:id/reject` | reject |

## Tests

Publication rules, search hits and misses, comment queueing, invalid comments,
approval flow, scope denial, single-decision rule, RSS content and draft 404s.

## Known limitations

* No comment spam protection beyond validation (no CAPTCHA, no rate limit).
* Comment notification emails are not implemented.
* The feed is regenerated per request; there is no cache.
