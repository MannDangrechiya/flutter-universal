# Tools

## Implemented: the `flutter-universal` CLI

[`flutter_universal/`](flutter_universal/) is a working, read-only Dart CLI: `doctor`, `inspect`, `audit`, `report`, `skills`, `validate`. See its [README](flutter_universal/README.md) for usage, exit codes, and design guarantees. Original command plan (doctor/inspect/audit/skills/report) is implemented; `report` is implemented as `audit --format json`.

The CLI defaults to read-only and never edits project files — matching this repository's original direction. Tests: 22 unit tests; command runs are recorded in `docs/audits/`.
