# Changelog

All notable changes to `flutter_universal_core` are documented here. Format based on Keep a Changelog; package follows SemVer. Statuses stay honest: scope of the 1.0.0 stability claim is the documented API surface (`Evidence`, `Failure`, `AuditReport` and related types).

## [1.2.0] - 2026-12-28

### Added
- `Failure.toJson()` for safe JSON serialization of `source`, `code`, `message`,
  `statusCode`, `retryable`, and `details` while omitting `cause`.
- Fixed README usage snippet, added Issues/License/FAQ sections, and added unit
  tests (17/17 passing).

## [1.1.0] - 2026-12-13

### Added
- `FindingConfidence` (`confirmed` / `potentialRisk`) and optional `ruleId`, `category`, `confidence`, `skill`, and `evidenceSnippet` fields on `Finding`.
- Optional `schemaVersion` field on `AuditReport` (used by `flutter_universal doctor` `1.1.0` JSON output while keeping `1.0.x` JSON keys backward-compatible).

## [1.0.1] - 2026-12-13

### Fixed
- Metadata: the description is now inside the 60-180 character range that
  pub.dev requires, and `repository` points at this package's folder so the
  source URL verifies.
- Added `example/main.dart` so the pub.dev example tab has content and the
  documentation score is complete. No API change.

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
