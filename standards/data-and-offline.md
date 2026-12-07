# FU-DATA-001 — Data, persistence and offline-first

## Scope

All local persistence: SQLite/Drift, Isar, Hive, SharedPreferences, secure storage, and file storage. This standard requires **trade-off documentation**, never a declaration that one store is universally best.

## Store-selection decision table (SHOULD be answered per project)

| Concern | Options and their trade-off |
|---|---|
| Relational queries + migrations | Drift/SQLite — schema-verified migrations, SQL expressivity; heavier setup |
| Object/document lookups | Isar/Hive — fast no-SQL reads; manual referential integrity |
| Key-value prefs | SharedPreferences — trivial; no querying; not for large blobs |
| Secrets | Secure storage (platform keystore/Keychain) — protected-at-rest against casual access; still readable by a rooted device owner |
| Files/media | App documents/cache dirs with explicit cleanup rules |

1. Chosen stores and reasons MUST be recorded (ADR). Deciding "because the tutorial used it" is not a recorded reason.
2. Migrations MUST be tested: at minimum, migration from the prior shipped schema version is exercised in tests with representative data. Untested migrations are release blockers.
3. Repository pattern: data sources MUST sit behind repository abstractions owned by the domain layer; widget code MUST NOT touch the store directly.
4. Offline-first requires an explicit **sync contract**: which entities sync, which direction wins on conflict (last-write, server-authoritative, manual merge), and how users see conflicts. Silent data loss is a release blocker.
5. Personal data stored locally MUST have a product-defined deletion path (logout/cache-clear behavior) and SHOULD document what remains on disk.
6. Backups/restoration: on platforms where OS backup applies, secrets and large caches SHOULD be excluded explicitly; behavior declared per platform rather than defaulted silently.
7. Schema/types: stored data MUST be versioned from day one (implicit `v0` counts but must be written down).

## Verification

- Migration tests run against on-disk fixtures (recorded).
- Conflict-resolution behavior MUST have table-driven tests for every declared rule.
- Storage-layer tests MUST run where the store's test support exists; if a store cannot run in the host CI, that limitation is recorded as skipped-with-reason, never as passing.
