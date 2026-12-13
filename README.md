# Flutter Universal

[![pub.dev — core](https://img.shields.io/pub/v/flutter_universal_core.svg)](https://pub.dev/packages/flutter_universal_core)
[![pub.dev — testing](https://img.shields.io/pub/v/flutter_universal_testing.svg)](https://pub.dev/packages/flutter_universal_testing)
[![GitHub release](https://img.shields.io/github/v/release/MannDangrechiya/flutter-universal)](https://github.com/MannDangrechiya/flutter-universal/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**An open-source Flutter engineering platform for AI-assisted development and production-quality applications.**

Flutter Universal combines portable AI-agent skills, reusable Flutter packages, a developer CLI, engineering standards, automated verification, and CI templates.

> **Current status (v1.0.0, honest):** the platform core is stable — `flutter_universal_core`, `flutter_universal_testing` and the FU-UI-001 standard are SemVer-committed STABLE capabilities with executed evidence (55 package/example tests, verified web and Android builds). The read-only CLI, ten canonical skills and five BETA standards are usable today; agent adapters remain EXPERIMENTAL (format-verified, live agent verification open); 26 capabilities remain PLANNED. Statuses are tracked in [`registry/capabilities.yaml`](registry/capabilities.yaml) — read [`docs/REGISTRY.md`](docs/REGISTRY.md) for what PLANNED/EXPERIMENTAL/BETA/STABLE mean here. Stable core does not mean a guarantee that every project is overflow-free, secure, or performant.

## Goals

- Work with existing and new Flutter projects without assuming a particular architecture.
- Keep engineering standards independent of any one AI coding agent.
- Provide optional, composable Flutter packages and CLI workflows.
- Turn important standards into repeatable tests and CI checks.
- Support Android, iOS, web, Windows, macOS, and Linux where the underlying Flutter feature and dependencies support them.

## Repository map

```text
.
├── .github/                 # issue templates and CI workflows
├── agents/                  # verified agent adapters (claude/, codex/, cursor/)
├── docs/                    # architecture, compatibility, audits, getting started
├── examples/                # verified example apps (adaptive_form)
├── packages/                # flutter_universal_core, flutter_universal_testing
├── registry/                # machine-readable capability registry
├── skills/                  # 10 canonical AI engineering skills
├── standards/               # normative engineering standards (15 standards)
├── templates/               # analysis_options + responsive test scaffold
├── tools/                   # flutter-universal CLI + local gate script
├── CONTRIBUTING.md
├── LICENSE
├── ROADMAP.md
└── SECURITY.md
```

## Quick start

1. [Getting started](docs/GETTING_STARTED.md) — run the CLI, use the skills/packages.
2. [Architecture](docs/ARCHITECTURE.md)
3. [Capability registry](registry/capabilities.yaml) + [status semantics](docs/REGISTRY.md)
4. [Core standards](standards/README.md)
5. [Skills](skills/README.md)
6. [Compatibility](docs/COMPATIBILITY.md) — what was actually executed and where
7. [Contribution guide](CONTRIBUTING.md)

## Design principles

1. **Inspect before changing:** understand the host project's SDK, architecture, conventions, tests, and constraints first.
2. **Opt in to mutations:** audit-only by default; require explicit approval for code changes, dependency upgrades, destructive operations, commits, pushes, and releases.
3. **Evidence over claims:** report commands, test coverage, platform coverage, and known gaps. Never mark a feature STABLE because its documentation exists; never claim a test passed without executing it.
4. **Composable:** adopt one skill, package, template, or workflow without adopting the whole platform.
5. **Compatibility is explicit:** declare tested Flutter/Dart versions, platforms, and dependencies.
6. **No false universality:** distinguish universal guidance from project- or platform-specific implementation.
7. **Accessibility is functional:** support text scaling, semantics, keyboard navigation where relevant, contrast, and localization.

## AI-agent compatibility

The canonical skills are plain Markdown with structured metadata. Agent adapters exist for Claude Code, Codex, and Cursor in `agents/`; adapters point to the canonical skill rather than silently forking its engineering rules. Formats were verified against official agent documentation; installed-behavior verification remains open (see `agents/README.md`).

## Supported platforms (v1.0.0 evidence)

| Platform | Status | Evidence |
|---|---|---|
| Android | VERIFIED | `flutter build apk --debug` (Phase 18) + CI `build-android` job |
| Web | VERIFIED | `flutter build web` (Phase 18) + CI `build-web` job |
| Windows | PARTIALLY VERIFIED | package tests run on Windows host; desktop-target build requires VS Build Tools |
| iOS | BLOCKED | requires macOS/Xcode; no platform-specific code exists |
| macOS | BLOCKED | requires macOS/Xcode; no platform-specific code exists |
| Linux | BLOCKED | no local WSL; CI runs tests on ubuntu but no Linux build job |

The packages contain no platform channels or native code; see
[`docs/audits/phase-18-cross-platform-verification-report.md`](docs/audits/phase-18-cross-platform-verification-report.md)
for the full matrix and commands.

## License

MIT. See [LICENSE](LICENSE).
