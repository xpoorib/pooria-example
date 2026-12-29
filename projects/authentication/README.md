# POORIA Identity — authentication service

Registration, login with lockout, HS256 access tokens, rotating refresh
tokens stored as digests, session listing, password change and an admin
surface with an audit log.

| | |
|---|---|
| Port | `8085` |
| Tests | `por test projects/authentication/tests` — 11 scenarios |

## Quick start

```bash
por run projects/authentication/src/main.pooria
open http://localhost:8085/api/docs
```

```bash
curl -s -X POST localhost:8085/api/v1/login \
  -H 'content-type: application/json' \
  -d '{"email":"admin@example.com","password":"PooriaDemo2026"}'
```

Demo accounts: `admin@example.com` (`auth:user auth:admin`) and
`member@example.com` (`auth:user`), password `PooriaDemo2026`.

## API

| Method | Path | Scope |
|---|---|---|
| POST | `/api/v1/register` | – |
| POST | `/api/v1/login` | – |
| POST | `/api/v1/refresh` | – |
| GET | `/api/v1/me` | `auth:user` |
| GET | `/api/v1/sessions` | `auth:user` |
| POST | `/api/v1/logout` | `auth:user` |
| POST | `/api/v1/password` | `auth:user` |
| GET | `/api/v1/admin/users` | `auth:admin` |
| POST | `/api/v1/admin/users/:id/lock` | `auth:admin` |
| GET | `/api/v1/admin/audit` | `auth:admin` |

## Security design

* Access tokens: HS256, 15 minutes, verified without a database read.
* Refresh tokens: opaque 32-byte values; only `SHA-256(token)` is stored, so a
  database leak does not hand over usable sessions. Rotation is single-use —
  replaying a consumed token returns 401.
* Five consecutive bad passwords lock an account for 15 minutes; the counter
  resets on success and locks are time based, not permanent.
* A failed login for an unknown address still performs a password check, so
  response timing does not become an account oracle.
* Changing a password revokes every refresh token for that account.
* Every login, lockout and password change is written to `audit`.

## Tests

Registration and weak-password rules, duplicate emails, the five-failure
lockout and its admin release, token claims, refresh rotation and replay,
logout revocation, password change revocation, admin scope boundary, audit
contents and session listing.

## Known limitations

* PBKDF2 iteration counts are deliberately low (24) because interpreted
  SHA-256 costs ~2 ms per block; see `docs/GAP-AUDIT.md`. Use a native
  implementation before production.
* Refresh tokens are not bound to a device fingerprint.
* No email verification, password reset flow or OAuth providers.
