# Security policy

## Reporting a vulnerability

Open a private security advisory on this repository (Security → Advisories → New draft
advisory) rather than a public issue. Please include the affected project, the platform
(`por version`), a reproduction and the impact you believe it has. Expect an initial reply
within a week; this is a volunteer-maintained examples repository, not a product with an
on-call rotation.

## Scope

In scope: the framework modules in `frameworks/` and the applications in `projects/`.

Out of scope: the POORIA compiler and runtime themselves (report those to
[xpoorib/pooria-language](https://github.com/xpoorib/pooria-language)), and anything that
requires modifying a database file by hand.

## What this repository does and does not promise

The applications demonstrate real security decisions: PBKDF2 password hashes with per-hash
salts, single-use refresh tokens stored as digests, constant-time digest comparison, HS256
token verification, CSRF tokens bound to sessions, scope checks on every privileged route,
validated uploads, and shortener targets restricted to `http`/`https`.

They are demonstrations running on an interpreted runtime without native crypto, and they
are **not** production systems. Specifically:

* PBKDF2 iteration counts are 16–24 because interpreted SHA-256 costs roughly 2 ms per block.
  Production systems should use a native implementation with a six-figure count.
* Servers are single-threaded; there is no protection against resource exhaustion under load.
* Sessions are held in process memory, so restarting a server logs everyone out.
* The demo credentials (`PooriaDemo2026`) are public by design and must never be reused.

## Handling secrets

Configuration reads `APP_SECRET`, `DB_PATH`, `PORT` and `BASE_URL` from the environment. When
`APP_SECRET` is unset the bootstrap layer generates an ephemeral secret and prints a warning,
so tokens do not survive a restart. No secrets are committed to this repository, and the
example `.env`-style files in the docs use placeholders only.
