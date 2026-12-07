# Changelog

All notable changes to Flutter Universal are documented here.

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
