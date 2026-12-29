# Database guide

POORIA ships a small document database in the standard library (`DB`). It is a real store: 4 KB
pages, a write-ahead log, an index file, checksums, transactions and a recovery path. This guide
covers how the ORM layer uses it and — importantly — where it stops.

## Opening a store

```pooria
use DB.
use "../../../frameworks/orm/orm".

let db be DB.open("./data/app.db").     # creates pages and an index when absent
DB.close(db).                            # flushes and unlocks
```

`DB.open` takes a lock file (`app.db.lock`, 2 s timeout) so two processes cannot open the same
store. The sidecar files are part of the store: `app.db` (pages), `app.db.idx` (index),
`app.db.wal` (log). Do not copy one without the others.

In the applications this is wrapped:

```pooria
let db be app.open_store(cfg.db_path).   # inside the module that will read it
```

Opening inside the application module matters: POORIA 0.1 gives each module instance its own state,
and reaching the same file through two import chains yields two instances. See
[`GAP-AUDIT.md`](GAP-AUDIT.md), finding 3.

## Documents

```pooria
let device as Map[Any, Any] be orm.put(db, "devices", {"name": "Edge-1", "status": "online"}).
# device now has id, created_at, updated_at
orm.get(db, "devices", values.text_of(device, "id", "")).
orm.update(db, "devices", id, {"status": "offline"}).
orm.remove(db, "devices", id).
orm.find_by(db, "devices", "name", "Edge-1").
```

Record format v1 caps a document at roughly 3.4 KB. `projects/file-manager` hits that limit
honestly: contents are split into 2 KB chunks and reassembled on download.

## Schemas and migrations

```pooria
function migrate(db as Db) as List[Any]
  return schema.migrate(db, [
    {"name": "001-devices", "up": function() as Void
      schema.define(db, "devices", {
        "name": {"required": true, "type": "text", "min_len": 3},
        "status": {"type": "text", "one_of": ["online", "offline", "maintenance"]}
      }).
    end}
  ]).
end
```

`schema.migrate` runs each migration once, records its name, and returns the list of migrations it
applied this run (which the entry points print). `schema.describe(db, collections)` reports declared
fields, and `schema.migration_names(db)` lists what has been applied.

Validation in a schema is advisory for the ORM: it describes intent and documents the collection.
Enforcement happens in routes through `validate`, which is where request bodies arrive.

## Transactions, and why the applications avoid them

The ORM offers `transaction(db, body)` with `DB.begin`/`commit`/`rollback`. In POORIA 0.1 a commit
does not leave the page allocator consistent, and **records written after a transaction are lost
when the process restarts**. Reproduced in [`GAP-AUDIT.md`](GAP-AUDIT.md), finding 2:

```
put "before" → transaction { put "inside" } → put "after" → close
reopen: ids = 3, readable records = 2      # "after" is gone
```

The consequences in this repository:

* migrations write directly and record themselves immediately, so re-running is safe;
* checkout in `projects/ecommerce` validates, decrements, then inserts, in that order, and the
  README states that a crash between steps can leave stock reserved without an order;
* no project uses `transaction` for correctness-critical work.

Inside a single process the store behaves consistently, which is why in-process tests pass either
way. That is exactly why the reproduction is documented rather than hidden.

## Durability and restarts

* Writes are visible to the writing process immediately.
* On open, the WAL is replayed and then truncated (a checkpoint). On close, pages and the log are
  synced.
* CLIs must call `close_store` before exiting, otherwise the WAL is left for the next process to
  replay. `projects/task-manager/src/main.pooria` does this before returning an exit code.
* Concurrent writers are prevented by the lock file, not by MVCC.

## Integrity

```pooria
let result as List[Any] be DB.integrity(db).   # [good_pages, bad_pages]
```

`projects/database-manager` exposes this at `/integrity` and reports the verdict, which is a useful
smoke test after an unclean shutdown.

## Backup and restore

There is no `pg_dump`. `projects/database-manager` builds a logical backup instead: every declared
collection exported as one JSON document (`/export.json`), and imported back with ids preserved
(`/import`), so restoring twice overwrites rather than duplicating.

## Performance notes

Measured in this checkout with `pooria 0.1.0` on a laptop-class machine:

| Operation | Rough cost |
| --- | --- |
| `orm.put` of a small document | ~3.5 ms |
| full scan of 200 documents with a filter | ~12 ms |
| 200k-iteration loop | ~0.05 s |

The interpreter, not the store, dominates. Nothing here is tuned for throughput; reads go through
index entries and a page cache, and every aggregation the applications do (`count_by`, `group_by`,
funnels) happens in memory over `orm.all`, which is fine for demo scale and wrong for millions of
rows.
