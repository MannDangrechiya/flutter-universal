# Flutter Universal

[![pub.dev — core](https://img.shields.io/pub/v/flutter_universal_core.svg)](https://pub.dev/packages/flutter_universal_core)
[![pub.dev — testing](https://img.shields.io/pub/v/flutter_universal_testing.svg)](https://pub.dev/packages/flutter_universal_testing)
[![GitHub release](https://img.shields.io/github/v/release/MannDangrechiya/flutter-universal)](https://github.com/MannDangrechiya/flutter-universal/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Free, open-source tools that help humans and AI coding agents build Flutter apps to a professional standard.**

It gives you three things that work together or on their own:

1. **Two Flutter packages** (on pub.dev) — reliable building blocks plus an automatic responsive-layout test.
2. **A CLI inspector** — checks any Flutter project and reports what's missing (tests, CI, lint setup).
3. **10 AI-agent skills** — Markdown rulebooks that make Claude Code, Codex, or Cursor follow your engineering standards instead of guessing.

---

## 📦 Use the packages (from pub.dev)

**Zero-UI contracts** — normalized error handling and evidence-based verification models:

```yaml
dependencies:
  flutter_universal_core: ^1.1.0
```

**Responsive-layout test harness** — runs your widgets through a fixed matrix of screens (small phone, phone with keyboard, tablet, landscape, large text scaling) and fails the test naming the exact case if anything overflows:

```yaml
dev_dependencies:
  flutter_universal_testing: ^1.1.0
```

Then run `flutter pub get` as usual. Full API and examples: [`flutter_universal_core`](https://pub.dev/packages/flutter_universal_core) · [`flutter_universal_testing`](https://pub.dev/packages/flutter_universal_testing).

**Toolkit packages** — small, dependency-free building blocks, maintained in
[`packages/`](packages/):

| Package | What it gives you | Version |
|---|---|---|
| [`dart_core_toolkit`](packages/dart_core_toolkit/) | `Result`, `AppException` hierarchy, `Money`, `PhoneValidator`, `AppLogger` | [0.2.1 on pub.dev](https://pub.dev/packages/dart_core_toolkit) |
| [`dart_api_response_kit`](packages/dart_api_response_kit/) | `ApiResponse`, `ApiException`, `PagedResult`, backoff `RetryPolicy` | [0.2.1 on pub.dev](https://pub.dev/packages/dart_api_response_kit) |
| [`flutter_glass_ui`](packages/flutter_glass_ui/) | `GlassButton`, `GlassCard`, breakpoints, badges, press feedback | [0.2.1 on pub.dev](https://pub.dev/packages/flutter_glass_ui) |
| [`flutter_book_viewer`](packages/flutter_book_viewer/) | `BookFlipViewer`, collage grid, page indicator | [0.2.1 on pub.dev](https://pub.dev/packages/flutter_book_viewer) |

Each toolkit package passes `analyze`, `format`, tests, and
`pub publish --dry-run` (0 warnings). Release steps for the next version are in
[`docs/PUBLISHING_CHECKLIST.md`](docs/PUBLISHING_CHECKLIST.md).

## 🔍 Check a project with the CLI

```bash
git clone https://github.com/MannDangrechiya/flutter-universal.git
cd flutter-universal/tools/flutter_universal
dart pub get

dart run bin/main.dart doctor -p <your-app>   # read-only project & UI audit
dart run bin/main.dart fix -p <your-app>      # dry-run diff preview (--apply to write)
dart run bin/main.dart inspect -p <your-app>  # project inventory
dart run bin/main.dart audit -p <your-app>    # config-only audit with recommendations
```

The CLI never modifies the project it inspects.

## 🤖 Give your AI agent the standards

Canonical skills are plain Markdown — no plugin, no lock-in:

- **Claude Code** — copy a skill folder into `.claude/skills/` (see [`agents/claude/`](agents/claude/README.md))
- **Codex** — copy the routing block into your `AGENTS.md` (see [`agents/codex/`](agents/codex/README.md))
- **Cursor** — install the `.mdc` rule (see [`agents/cursor/`](agents/cursor/README.md))

Each adapter documents exactly what was verified and what wasn't, plus update/removal steps.

---

## Current status (honest)

| Part | Status |
|---|---|
| `flutter_universal_core` 1.1.0 (pub.dev: 1.0.1), `flutter_universal_testing` 1.1.0, FU-UI-001 standard | **STABLE** — 16 + 12 tests pass locally, example app passes 6/6 viewport cases, web + Android builds verified in CI |
| `dart_core_toolkit`, `dart_api_response_kit`, `flutter_glass_ui`, `flutter_book_viewer` | **EXPERIMENTAL** — published at 0.2.1, 160/160 pub points each, 67 + 58 + 22 + 25 tests |
| CLI and 10 skills | Usable today, 29 CLI tests, format-verified |
| Agent adapters (Claude Code / Codex / Cursor) | **EXPERIMENTAL** — live in-agent verification still open |
| iOS / macOS / Linux builds | **NOT YET VERIFIED** — need macOS / Linux machines; packages contain no platform-specific code |

Full evidence: [`docs/audits/`](docs/audits/) · machine-readable status for every capability: [`registry/capabilities.yaml`](registry/capabilities.yaml) (status meanings: [`docs/REGISTRY.md`](docs/REGISTRY.md)).

> Stable core does not mean a guarantee that every project is overflow-free, secure, or performant — it means the contracts, tests, and evidence behind these capabilities are real and repeatable.

## Supported platforms

| Platform | Status | Evidence |
|---|---|---|
| Android | ✅ VERIFIED | `flutter build apk --debug` + CI `build-android` job |
| Web | ✅ VERIFIED | `flutter build web` + CI `build-web` job |
| Windows | ⚠️ PARTIAL | tests run on Windows; desktop build needs Visual Studio |
| iOS / macOS | ⛔ Not verified | requires macOS/Xcode |
| Linux | ⛔ Not verified | requires Linux/WSL |

## Learn more

1. [Getting started](docs/GETTING_STARTED.md) — run the CLI, use the skills/packages
2. [Architecture](docs/ARCHITECTURE.md)
3. [Capability registry](registry/capabilities.yaml) + [status semantics](docs/REGISTRY.md)
4. [Core standards](standards/README.md)
5. [Skills](skills/README.md)
6. [Compatibility record](docs/COMPATIBILITY.md) — what was actually executed and where
7. [Contributing](CONTRIBUTING.md) · [Security policy](SECURITY.md) · [Roadmap](ROADMAP.md)

## Design principles

1. **Inspect before changing** — understand a project's SDK, architecture, and tests first.
2. **Opt in to mutations** — audit-only by default; changes, commits, pushes, and releases always require explicit approval.
3. **Evidence over claims** — never claim a test passed without executing it; never mark a capability STABLE just because its documentation exists.
4. **Composable** — adopt one skill, package, or template without adopting the rest.
5. **Compatibility is explicit** — tested Flutter/Dart versions, platforms, and dependencies are declared.
6. **No false universality** — universal guidance is separated from platform-specific implementation.
7. **Accessibility is functional** — text scaling, semantics, keyboard navigation, contrast, and localization are tested, not promised.

## Repository map

```text
.
├── .github/                 # issue templates, PR template, CI workflows
├── agents/                  # agent adapters (claude/, codex/, cursor/)
├── docs/                    # architecture, compatibility, getting started, audits
├── examples/                # verified example app (adaptive_form)
├── packages/                # flutter_universal_core, flutter_universal_testing
├── registry/                # machine-readable capability registry
├── skills/                  # 10 canonical AI engineering skills
├── standards/               # normative engineering standards
├── templates/               # analysis_options + responsive test scaffold
└── tools/                   # flutter-universal CLI + verify_all gate script
```

## License

MIT — see [LICENSE](LICENSE). Contributions welcome via [CONTRIBUTING.md](CONTRIBUTING.md).
