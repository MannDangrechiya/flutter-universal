# Packages

Reusable packages are gated on demonstrating a reusable use case, a stable API
boundary, and executable tests. The gate (FU-PKG-003 in
`registry/capabilities.yaml`) is: no empty placeholder packages.

## Shipped

| Package | Version | Purpose | Status (registry) |
|---|---|---|---|
| [`flutter_universal_core`](flutter_universal_core/) | 1.1.0 | Zero-UI primitives: `Failure`/`FailureSource` (FU-NET-001 error contract), `Evidence`/`VerificationState` (four-state verification), `AuditReport`/`Finding` models (FU-CORE-001). Pure Dart, zero dependencies. | STABLE |
| [`flutter_universal_testing`](flutter_universal_testing/) | 1.1.0 | Widget-test harness for the FU-UI-001 responsive matrix: viewport cases with text scaling, keyboard insets, safe-area padding, and exception capture with case attribution. | STABLE |
| [`dart_core_toolkit`](dart_core_toolkit/) | 0.2.1 | `Result` with guard/extensions, `AppException` hierarchy, `Money`, `PhoneValidator`, structured `AppLogger`. Zero dependencies. | EXPERIMENTAL (FU-PKG-004) |
| [`dart_api_response_kit`](dart_api_response_kit/) | 0.2.1 | `ApiResponse`, `ApiException` with HTTP semantics, `PagedResult`, exponential-backoff `RetryPolicy.run`. Zero dependencies. | EXPERIMENTAL (FU-PKG-005) |
| [`flutter_glass_ui`](flutter_glass_ui/) | 0.2.1 | Glassmorphic `GlassButton` / `GlassCard`, `WindowSize` breakpoints, `PressableScale`, overflow-safe `StatusBadge` with semantics. | EXPERIMENTAL (FU-UI-003) |
| [`flutter_book_viewer`](flutter_book_viewer/) | 0.2.1 | `BookFlipViewer` with two-page spreads, `CollageSlot` / `CollageGrid` / `CollageTemplates`, `PageIndicator`. | EXPERIMENTAL (FU-UI-004) |

All six packages are published on pub.dev: `flutter_universal_core` (`1.1.0`), `flutter_universal_testing` (`1.1.0`), and the four toolkit packages (`0.2.1` with full READMEs, example folders, and verified `repository` URLs). Release steps are in [`docs/PUBLISHING_CHECKLIST.md`](../docs/PUBLISHING_CHECKLIST.md).

## Publishing from this repository only

The old standalone repositories (`dart_core_toolkit`, `flutter_network_kit`,
`flutter_glass_ui`, `flutter_book_viewer`) hold the single-file `0.1.0` API and
are stale. Do not edit or publish from them. All package metadata
(`repository`, `issue_tracker`, `homepage`) points at this repository.

## Deliberately not created yet

- Original provisional list preserved: `flutter_universal_core`,
  `flutter_universal_layout`, `flutter_universal_test` (now realized as
  `flutter_universal_testing`).
- Additional candidates (`flutter_universal_networking`, `flutter_universal_errors`,
  `flutter_universal_accessibility`, `flutter_universal_design_system`) remain
  gated by FU-PKG-003: each must document a concrete reuse case, declare
  platforms, and pass tests before existing. Their absence at this registry
  version is a recorded decision, not an oversight.
