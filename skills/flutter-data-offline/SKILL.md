---
name: flutter-data-offline
description: Audit and improve Flutter persistence and offline behavior per FU-DATA-001 — store selection vs trade-offs, migration correctness, repository boundaries, sync/conflict contracts, deletion/backup paths. Use when adding persistence, planning sync, fixing migration bugs, or reviewing data deletion behavior.
---

# Flutter Data and Offline

## Mission

Make persistence explicit: what is stored where, which schema version runs, what happens offline, which side wins a conflict, and how personal data leaves the device. Store choices are documented trade-offs, not defaults.

## Before editing

Inventory stores in use (from dependencies *and* code call sites), their schema/migration definitions, repository boundaries, and any sync logic. Run baseline analyzer/tests with exact results.

## Triggers

- New persistence feature; "data disappears on update"; conflict reports; untested migrations; deletion or logout requirements; backup-related findings.

Excluded when: backend schema design is requested (out of scope).

## Workflow

1. Build the data map: entity → store → schema version → accessed via (repository? direct?) → sync direction.
2. Audit migrations: every shipped schema version has a tested path from its predecessor; untested ones are release-blocker findings.
3. Audit boundaries: store access outside repositories; DTO/domain entanglement.
4. Audit offline posture: reads (staleness surfaced?), writes (queued explicitly? conflict rule stated?), and whether either is silently inconsistent.
5. Audit deletion/backup: logout/cache-clear behavior; OS-backup class exclusions; state what remains on disk.
6. Test-first: fixture-based migration tests; table-driven conflict tests. Then, with approval, apply scoped fixes.

## Approval gates

Edits need per-batch approval. Separately approved: changing/adding stores, destructive migrations (require a backup/export step), enabling OS backup of app data, changing the conflict rule.

## Deliverable

Data map; findings (file:line evidence); migration/conflict/deletion test results; applied changes; four-state result record (passed/failed/skipped/n-a per store); limitations for stores that cannot run on this host.

## Verification and acceptance criteria

- Every store in the map has at least one database-level test or a recorded "cannot run here" label with reason.
- Migration tests run against serialized fixture data, not freshly constructed same-version schemas.
- The conflict rule in the code matches the documented rule, in both directions.

## Known limitations

- Encrypted-store behavior under rooted devices cannot be verified here; report as platform-managed assurance, not absolute privacy.
- Sync semantics with real network conditions require device/integration verification; record the manual checklist.
