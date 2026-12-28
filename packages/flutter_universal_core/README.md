# flutter_universal_core

[![pub.dev](https://img.shields.io/pub/v/flutter_universal_core.svg)](https://pub.dev/packages/flutter_universal_core)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Zero-UI reusable primitives for the Flutter Universal platform. **Pure Dart** — no Flutter dependency — so the CLI, packages, and agent tooling can share one vocabulary.

## What's inside

- **`Failure` / `FailureSource`** — normalized failure contract per FU-NET-001. Repositories convert transport/parse/domain errors into `Failure`s; UI code never branches on raw HTTP codes.
- **`Evidence` / `VerificationState`** — the four-state verification semantics (`passed`, `failed`, `skipped`, `notApplicable`) enforced structurally; skipped/not-applicable records require a stated reason.
- **`AuditReport`, `Finding`, `FindingConfidence`, `Severity`, `UnknownFact`** — audit-report models per FU-CORE-001; findings carry evidence locations and `confirmed` vs `potential_risk` confidence, unknowns are first-class.

## Usage

```dart
import 'package:flutter_universal_core/flutter_universal_core.dart';

// At a repository error boundary:
Failure mapNetworkError() {
  return const Failure(
    source: FailureSource.network,
    message: 'No connection',
    retryable: true,
  );
}

// In a verification report:
final evidence = Evidence.passed(
  check: 'dart analyze',
  command: 'dart analyze',
  outputExcerpt: 'No issues found!',
);
```

## API surface

| Type | Purpose |
|---|---|
| `Failure`, `FailureSource` | domain error contract (FU-NET-001) |
| `Evidence`, `VerificationState` | verification reporting (FU-TEST-001) |
| `AuditReport`, `Finding`, `FindingConfidence`, `Severity`, `UnknownFact` | audit models (FU-CORE-001) |

## Compatibility

- Dart SDK `>=3.6.0 <4.0.0`. Tested against Dart 3.13.2 (Flutter 3.47.2 stable).
- Platforms: all (pure Dart). No plugin platforms involved.
- **Dependencies: none.** This is deliberate; any new dependency needs a documented justification.

## Limitations

- No Flutter-specific types (by design — see `flutter_universal_testing` for widget-side harnesses).
- `Failure.code` has no fixed registry yet; adopters define their own stable codes.
- `AuditReport.toJson()`, `FindingJson.toJson()`, and `EvidenceJson.toJson()` provide JSON serialization for reports; `Failure` JSON mapping is left to adopters at the boundary.

## Verification

```bash
cd packages/flutter_universal_core
dart format --set-exit-if-changed .
dart analyze
dart test
```

Latest executed results are recorded in `docs/audits/` phase reports.

## Installation

```yaml
dependencies:
  flutter_universal_core: ^1.1.0
```

Published on pub.dev: https://pub.dev/packages/flutter_universal_core

## Example

A runnable example is in [`example/main.dart`](example/main.dart).

## Related packages

- [`flutter_universal_testing`](https://pub.dev/packages/flutter_universal_testing) —
  the widget-test harness whose results become `Evidence`.
- [`dart_core_toolkit`](https://pub.dev/packages/dart_core_toolkit) — `Result`
  and exception types for the same boundary.

Or as a path dependency from a local clone:

```yaml
dependencies:
  flutter_universal_core:
    path: ../flutter-universal/packages/flutter_universal_core
```

## Issues and contributions

Report a bug or request a feature in the
[issue tracker](https://github.com/MannDangrechiya/flutter-universal/issues).
Read
[CONTRIBUTING.md](https://github.com/MannDangrechiya/flutter-universal/blob/main/CONTRIBUTING.md)
before you open a pull request.

## License

MIT — see [LICENSE](LICENSE) and [CHANGELOG](CHANGELOG.md).

## FAQ & Troubleshooting

- **How do I serialize `Failure` safely?** Call `failure.toJson()`, which serializes `source`, `code`, `message`, `statusCode`, `retryable`, and `details` while omitting `cause` so internal exceptions are never leaked.
