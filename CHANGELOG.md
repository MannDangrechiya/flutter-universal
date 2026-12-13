# Changelog

All notable changes to Flutter Universal are documented here.

## [1.1.0] - 2026-12-13

### Added
- `flutter_universal doctor`: read-only project auditor combining SDK checks, `ProjectFacts` inventory, and static Dart source scanning across Responsive UI (`FU-RESP-001..003`), Accessibility (`FU-A11Y-001..004`), Forms & Keyboard (`FU-FORM-001..004`), and Testing (`FU-TEST-001..002`).
- Confidence classification (`FindingConfidence.confirmed` vs `FindingConfidence.potentialRisk`), `ruleId`, `category`, `skill`, and `evidenceSnippet` on `flutter_universal_core`'s `Finding` (with additive `schemaVersion: '1.1.0'` on `AuditReport`).
- `flutter_universal fix`: dry-run unified diff previewer (`--apply` opt-in, `.flutter_universal_backup/` + `--revert`, `--verify` post-apply format/analyze/test runner) with deterministic patches (`FU-A11Y-001`, `FU-FORM-002`) and test/CI scaffolding (`FU-TEST-002`, `FU-ENV-003`).
- `docs/V1_1_0_PROPOSAL.md`: architecture, command design, rules, security boundaries, and acceptance criteria.

## [0.2.0 ecosystem packages] - 2026-12-13

Published to pub.dev on 2026-12-13: `dart_core_toolkit`, `dart_api_response_kit`,
`flutter_glass_ui`, `flutter_book_viewer` at `0.2.0`.

### Added
- `packages/dart_core_toolkit` 0.2.0 — source split, `NetworkException` / `StorageException` / `ValidationException`, `LogLevel` + logger sink, `Result` extensions; 67 tests.
- `packages/dart_api_response_kit` 0.2.0 — source split, documented exponential backoff in `RetryPolicy`; 58 tests.
- `packages/flutter_glass_ui` 0.2.0 — `GlassCard`, `WindowSize` breakpoints, one-label semantics for `GlassButton` / `StatusBadge`; 22 widget tests.
- `packages/flutter_book_viewer` 0.2.0 — `CollageGrid`, `PageIndicator`, `CollageSlot` bounds checks via `ArgumentError`; 25 widget tests.
- `example/` apps and `topics:` metadata for all four packages; `flutter_universal_testing` 1.1.0 adds the `a11y-320x568@2.0x` matrix case.

### Fixed
- `flutter_book_viewer`: duplicate `_PageIndicatorDot`, non-`ArgumentError` slot validation, missing dot keys, unused loop variable.
- `flutter_glass_ui`: explicit semantics labels were merged with visible text.
- `flutter_universal_testing`: invalid UTF-8 in `CHANGELOG.md`.
- `docs/audits/phase-22-ecosystem-consolidation-report.md` now records the executed evidence the registry already referenced.

## [1.0.0] - 2026-12-11

### Added
- First stable release of the platform core: [`flutter_universal_core` 1.0.0](https://pub.dev/packages/flutter_universal_core) and [`flutter_universal_testing` 1.0.0](https://pub.dev/packages/flutter_universal_testing) are published on pub.dev as SemVer-committed STABLE packages with in-package LICENSE files and real repository metadata.
- FU-UI-001 (responsive layout & overflow resilience) promoted to STABLE on executed evidence.
- CI: additive `build-web` and `build-android` jobs (ephemeral platform scaffolding, no deploy steps); all third-party actions pinned to commit SHAs; minimal `permissions: contents: read`; Flutter version pinned to the verified 3.50.1.
- Community files: structured issue templates, pull-request template, CODEOWNERS, Dependabot config (GitHub Actions + pub ecosystems).
- Adapter READMEs: update/removal procedures; package READMEs: installation sections.
- `docs/MIGRATION.md`, `docs/PUBLISHING_CHECKLIST.md`, README supported-platforms matrix.

### Changed
- Registry: `FU-PKG-001`, `FU-PKG-002` promoted EXPERIMENTAL → STABLE; `FU-UI-001` BETA → STABLE (limitations recorded in each entry).

### Not claimed stable (honest scope)
- Agent adapters remain EXPERIMENTAL (live agent verification open — Phase 17).
- iOS/macOS/Linux builds remain unverified (Phase 18 blockers).
- 5 standards stay BETA; 26 capabilities stay PLANNED.

## [2026-12-13] — Package Releases (`pub.dev`)

### Released
- `flutter_universal_core` `1.0.1`: published to `pub.dev` with `160/160` pub points.
- `flutter_universal_testing` `1.1.0`: published to `pub.dev` with `160/160` pub points.
- `dart_core_toolkit`, `dart_api_response_kit`, `flutter_glass_ui`, `flutter_book_viewer` (`0.2.1`): published to `pub.dev` with `160/160` pub points each.

## [0.1.0] - Unreleased

### Added
- Initial repository architecture and engineering principles.
- Initial roadmap and contribution/security policies.
- Canonical standards index.
- First responsive UI skill specification.
- Agent compatibility guidance.
- Package and CLI direction.

## [0.2.0] - Unreleased

### Added (platform expansion phases 0-11)

- Capability registry (`registry/capabilities.yaml`) with status gates; `validate` schema check (IDs, statuses, dependency cycles).
- Seven new engineering standards: architecture (FU-ARCH-001/002), state/navigation (FU-STATE-001/002), networking (FU-NET-001), data/offline (FU-DATA-001), performance (FU-PERF-001), design systems (FU-UI-101/102).
- Nine new canonical skills (discovery-audit, architecture, state/navigation, networking, testing strategy, security review, performance profiling, data/offline, platform compatibility) completing the original zero-overflow skill.
- `flutter_universal_core` package: Failure/Evidence/AuditReport primitives; 13 unit tests passing, zero dependencies.
- `flutter_universal_testing` package: FU-UI-001 responsive-matrix widget-test harness with exception attribution; 11 widget tests passing.
- `flutter-universal` read-only CLI: doctor/inspect/audit/report/skills/validate commands; 22 unit tests passing; JSON report export; registry validation with cycle detection.
- GitHub Actions CI (analysis + tests; no deploy steps) and `tools/verify_all.sh` local gate (9/9 passed locally).
- Agent adapters for Claude Code, Codex, Cursor — formats verified against official docs (2026-12); installed-behavior verification open, adapters marked EXPERIMENTAL.
- `adaptive_form` example app: 9 widget tests passing across the FU-UI-001 matrix.
- Analysis/templates, Phase 0 preservation report, Phase 10 security/performance validation with four-state results, getting-started + compatibility docs.
