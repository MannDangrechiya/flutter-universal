# Changelog

All notable changes to `flutter_universal_core` are documented here. Format based on Keep a Changelog; package follows SemVer. Statuses stay honest: scope of the 1.0.0 stability claim is the documented API surface (`Evidence`, `Failure`, `AuditReport` and related types).

## [1.0.0] - 2026-12-11

### Added
- MIT LICENSE file inside the package; real repository/issue-tracker/homepage metadata.

### Changed
- First stable release. The API surface below is SemVer-committed; breaking changes now require a major version bump.

## [0.1.0] - Unreleased

### Added
- `Failure` / `FailureSource` — normalized failure contract (FU-NET-001).
- `Evidence` / `VerificationState` — four-state verification semantics with enforced reasons for `skipped`/`notApplicable` (FU-TEST-001).
- `AuditReport`, `Finding`, `Severity`, `UnknownFact` — audit-report models (FU-CORE-001).
- 13 unit tests covering the above; analyzer-clean under `lints`.
