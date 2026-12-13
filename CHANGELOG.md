# Changelog

All notable changes to Flutter Universal are documented here.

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
