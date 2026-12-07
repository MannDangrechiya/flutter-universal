# Changelog

All notable changes to `flutter_universal_testing` are documented here. Format based on Keep a Changelog; package follows SemVer. Statuses stay honest: this package is not yet API-stable.

## [0.1.0] - Unreleased

### Added
- `ViewportCase` — configurable test viewport (logical size, dpr, text scale, keyboard insets, safe-area padding) with the FU-UI-001 minimum matrix bundled.
- `pumpViewportCase` — harness that pumps a widget under the case's MediaQuery, exercises it, and fails with the case label on any captured layout exception (nothing swallowed).
- 11 widget tests proving: the matrix cases, keyboard-inset simulation reaching the tree, text-scale application, overflow capture with attribution, and non-blanket behavior (a 400-px child legitimately fits in landscape).
