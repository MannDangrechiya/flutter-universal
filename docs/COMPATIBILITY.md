# Compatibility

## Actually tested (this repository's own artifacts)

| Artifact | Flutter | Dart | Host | Evidence |
|---|---|---|---|---|
| flutter_universal_core | — (pure Dart) | 3.14.0 | Windows x64 | 13 unit tests passed, format & analyze clean (also tested on 3.13.2) |
| flutter_universal (CLI) | — (pure Dart) | 3.14.0 | Windows x64 | 22 unit tests passed, format & analyze clean; doctor/inspect/audit/report/skills/validate executed |
| flutter_universal_testing | 3.50.1 stable | 3.14.0 | Windows x64 | 11 widget tests passed, format & analyze clean (also tested on 3.47.2) |
| adaptive_form example | 3.50.1 stable | 3.14.0 | Windows x64 | 9 widget tests passed, format & analyze clean, `flutter build web` not attempted (see platforms) |
| CI (GitHub Actions) | stable channel (workflow pins `channel: stable`, no exact version) | — | ubuntu-latest (as authored) | **authored, not executed** — no public repository/runners yet |

Declared SDK range of the packages: `>=3.6.0 <4.0.0`. This is inferred-compatible, not tested across that whole range; executed runs exist only on Dart 3.13.2 / Flutter 3.47.2 and Dart 3.14.0 / Flutter 3.50.1.

## Platforms

Per FU-PLAT-001, platform claims require evidence. Current state:

| Platform | Status |
|---|---|
| Windows | Host platform for all executed work. GUI windows build of the example: **not executed** (desktop build steps untested). |
| Android / iOS / Web / macOS / Linux | No executed builds. The `flutter build` steps exist as documented workflows (skills) but remain undocumented-only until run. The repository's own artifacts are pure-Dart or headless-testable — they do not require platform folders. |

## Agents

See `agents/README.md`: formats verified against official docs (2026-12); no installed-behavior verification.

## Policy

- New claims must update this file with the executed evidence.
- Removing this repository's honesty rules to promote a status is explicitly prohibited (CONTRIBUTING).
