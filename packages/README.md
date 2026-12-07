# Packages

Reusable packages are gated on demonstrating a reusable use case, a stable API boundary, and executable tests. The gate (FU-PKG-003 in `registry/capabilities.yaml`) is: no empty placeholder packages.

## Shipped (path-dependency quality, not yet published)

| Package | Purpose | Status (registry) |
|---|---|---|
| [`flutter_universal_core`](flutter_universal_core/) | Zero-UI primitives: `Failure`/`FailureSource` (FU-NET-001 error contract), `Evidence`/`VerificationState` (four-state verification), `AuditReport`/`Finding` models (FU-CORE-001). Pure Dart, zero dependencies. | EXPERIMENTAL |
| [`flutter_universal_testing`](flutter_universal_testing/) | Widget-test harness for the FU-UI-001 responsive matrix: viewport cases with text scaling, keyboard insets, safe-area padding, and exception capture with case attribution. | EXPERIMENTAL |

Both declare Dart `>=3.6.0 <4.0.0` and were verified against Flutter 3.47.2 stable / Dart 3.13.2. Publishing to pub.dev requires explicit maintainer authorization.

## Deliberately not created yet

- Original provisional list preserved: `flutter_universal_core`, `flutter_universal_layout`, `flutter_universal_test` (now realized as `flutter_universal_testing`).
- Additional candidates (`flutter_universal_networking`, `flutter_universal_errors`, `flutter_universal_accessibility`, `flutter_universal_design_system`) remain gated by FU-PKG-003: each must document a concrete reuse case, declare platforms, and pass tests before existing. Their absence at this registry version is a recorded decision, not an oversight.
