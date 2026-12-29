# Changelog

All notable changes to this repository are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the
project uses semantic versioning for the applications it ships.

## [Unreleased]

### Added
- `frameworks/`: nine framework families (20 modules) written in POORIA — core values,
  validation, auth (SHA-256, HMAC, PBKDF2, HS256 tokens, RBAC, sessions, guard), ORM with
  schemas and migrations, Web (HTML + cookie sessions + CSRF), API (router, pagination,
  rate limits, OpenAPI), CLI, testing, and a stack bootstrap layer.
- `projects/`: twelve independent applications — REST API, CMS, blog, URL shortener,
  e-commerce, authentication service, task manager, database manager, CLI toolkit, forum,
  file manager and analytics.
- 122 test cases across twelve suites, all green against `pooria 0.1.0`.
- Documentation: getting started, language overview, frameworks reference, database guide,
  API guide, architecture, gap audit and Linguist submission material.
- `linguist/`: valid language definition and TextMate grammar for `.pooria`, plus a
  submission guide. Recognition is **not** claimed.
- CI workflow that builds the POORIA toolchain from source and runs every suite.
- `tools/` and `tests/` helpers: suite runner and source inventory.

### Changed
- Migrations and checkout no longer use DB transactions, because a POORIA 0.1 commit makes
  records written afterwards disappear on restart (`docs/GAP-AUDIT.md`, finding 2).
- CLI entry points close the database before exiting so the write-ahead log is flushed.

### Fixed
- `query.search` no longer faults on documents that lack one of the searchable fields.
- OpenAPI documents templated paths as `{param}` instead of `:param`.
- `sessionauth` returns real 403/401 responses instead of 200 pages carrying an error body.

### Known issues
- POORIA 0.1 has no argv, so CLIs read `*_ARGS` or stdin.
- PBKDF2 iteration counts are low for interpreted SHA-256 (`docs/GAP-AUDIT.md`).
