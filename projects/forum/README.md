# POORIA Forum

Threads, replies, one-vote-per-member scoring, pinning, locking, search and a
moderator role — the classic bulletin board, implemented with server-rendered
HTML.

| | |
|---|---|
| Port | `8087` |
| Tests | `por test projects/forum/tests` — 8 scenarios |

## Quick start

```bash
por run projects/forum/src/main.pooria
open http://localhost:8087/
```

Accounts (password `PooriaDemo2026`):

| Account | Scopes |
|---|---|
| `member@example.com` | `forum:read forum:write` |
| `mod@example.com` | `forum:read forum:write forum:moderate` |
| `admin@example.com` | all three |

## Rules

* Creating a thread needs `forum:write`; titles are ≥ 6 characters, bodies
  ≥ 20, and slugs are derived from the title with collision suffixes.
* A member's second vote on the same thread **replaces** the first instead of
  stacking, so scores cannot be inflated by repeat clicks.
* Locking a thread refuses new replies at the route level and explains why.
* Pinning moves a thread to the top; the index orders pinned threads first,
  then by last activity.
* Pin, lock and future moderation actions require `forum:moderate`; a member
  attempting one gets a 403 naming the scope.

## Tests

Index order, search, session requirement and validation on creation, reply
storage and rendering, vote replacement and flipping, the moderator boundary,
locking behaviour and pin ordering.

## Known limitations

* Replies are soft-deleted only by moderators through the DB; there is no
  delete button in the UI yet.
* No pagination: the index renders every thread.
* No email digests, mentions or private messages.
