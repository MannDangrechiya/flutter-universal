# Getting started

## Who is this for?

1. **Maintainers of Flutter projects** who want AI agents to work inside their standards.
2. **Contributors to Flutter Universal itself** (this repo).

## Environment requirements

- Flutter SDK 3.x stable. This repository was verified against **Flutter 3.50.1 / Dart 3.14.0** (Windows x64 host; previously verified on Flutter 3.47.2 / Dart 3.13.2).
- Git.

## Use the skills in your own project

Canonical skills are plain Markdown. See `agents/` for per-agent installation (Claude Code: copy a skill folder into `.claude/skills/`; Codex: copy `AGENTS.md` routing to your project root; Cursor: install the `.mdc` rule). Each adapter states what has and has not been verified.

## Run the CLI against any Flutter project

```bash
git clone <this-repository>
cd flutter-universal/tools/flutter_universal
dart pub get

# Detect SDKs (read-only)
dart run bin/main.dart doctor

# Inspect a project
dart run bin/main.dart inspect --project ../..
# or: dart run bin/main.dart inspect -p ../../examples/adaptive_form

# Audit a project (text report; JSON: report command)
dart run bin/main.dart audit -p ../../examples/adaptive_form
```

The CLI never writes to the audited project. The only supported write is `--out <file>` on `audit`/`report`.

## Use the packages in a Flutter app

Add `flutter_universal_testing` from pub.dev:

```bash
flutter pub add --dev flutter_universal_testing
```

Or in `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_universal_testing: ^1.1.0
```

See `packages/flutter_universal_testing/README.md` (header + usage) — the widget-test harness that runs the FU-UI-001 responsive matrix with captured overflow exceptions. `flutter_universal_core` is pure Dart: adopt the `Failure`/`Evidence` contracts at your repository boundaries.

## Use the templates

- `templates/analysis_options.yaml` — lint set aligned with the standards.
- `templates/widget-test-scaffold.dart` — responsive-matrix test scaffold.

## Verify everything in this repository

```bash
bash tools/verify_all.sh     # macOS/Linux/Git Bash
```

Or on Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File tools/verify_all.ps1
```

## FAQ

**Q: Is this production-ready?**
`flutter_universal_core` (`1.0.1`) and `flutter_universal_testing` (`1.1.0`) are published on pub.dev and marked `STABLE`. The four toolkit packages (`0.2.1`) are published as `EXPERIMENTAL`, and agent adapters are format-verified (`EXPERIMENTAL`) until live runtime verification is recorded.

**Q: Does this force an architecture or state-management library?**
No. FU-ARCH-001 and FU-STATE-001 explicitly forbid library-forcing; the zero-overflow skill preserves existing conventions.

**Q: Does the zero-overflow guarantee mean "no overflow ever"?**
No — the skill and standard bound their claims to the tested matrix and require honest labeling of what remains manual (FU-UI-001).

**Q: Why is there no offline-first/Firebase code?**
Standard FU-DATA-001/FU-INT-001 define the contracts; implementations are gated on demonstrating reusable, testable use cases (FU-PKG-003) rather than filling directory names.

## Troubleshooting

| Symptom | Cause & fix |
|---|---|
| `registry file not found` from `validate` | Run from the repo root or pass `--registry <path>`. |
| `skills directory not found` from `skills` | Pass `--root <path>` pointing at a checkout's `skills/` directory. |
| On Windows, `--out /tmp/x.json` fails | Use a real Windows path; Git Bash's `/tmp` is not resolved inside the Dart process. |
| `flutter analyze` in the testing package resolves slowly the first time | Normal first pub resolution; subsequent runs are cached. |
