# Changelog

All notable changes to `flutter_universal_core` are documented here. Format based on Keep a Changelog; package follows SemVer. Statuses stay honest: this package is not yet API-stable.

## [0.1.0] - Unreleased

### Added
- `Failure` / `FailureSource` — normalized failure contract (FU-NET-001).
- `Evidence` / `VerificationState` — four-state verification semantics with enforced reasons for `skipped`/`notApplicable` (FU-TEST-001).
- `AuditReport`, `Finding`, `Severity`, `UnknownFact` — audit-report models (FU-CORE-001).
- 13 unit tests covering the above; analyzer-clean under `lints`.
