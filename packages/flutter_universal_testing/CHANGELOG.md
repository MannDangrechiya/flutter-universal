# Changelog

All notable changes to `flutter_universal_testing` are documented here. Format based on Keep a Changelog; package follows SemVer. Statuses stay honest: scope of the 1.0.0 stability claim is the documented API surface (`ViewportCase`, `pumpViewportCase`, `viewportHookKey`).

## [1.3.0] - 2026-12-28

### Added
- `textDirection` (`TextDirection.ltr` default) on `ViewportCase` and
  `pumpViewportCase` for RTL responsive layout testing.
- Added Issues/License/FAQ sections to `README.md` and RTL widget test (15/15
  passing).

## [1.2.0] - 2026-12-14

### Added
- `expectActionReachable(tester, finder)`: verifies that a primary action is scrolled into view (`ensureVisible`), hit-testable (`hitTestable`), and tappable across small viewports and high text scales (such as `393x852@1.8x` and `320x568@2.0x`), catching usability regressions even when no overflow exception is thrown.
- Updated `example/test/responsive_test.dart` and `README.md` with primary-action reachability verification.

## [1.1.1] - 2026-12-13

### Fixed
- Documentation: updated installation snippet in `README.md` to `^1.1.1` so pub.dev matches the published package version.

## [1.1.0] - 2026-12-13

### Added
- `example/` app and test that run a sign-in form through the whole matrix.
- Metadata: shorter description inside the pub.dev range and a `repository`
  URL that points at this package's folder.
- New default matrix case `a11y-320x568@2.0x`: the extreme small-screen + 200% text-scale combination (the layout-bug class that normal widget tests miss). Consumers running the default matrix will now execute 6 cases; a failure here means a genuine overflow, not a harness issue.

## [1.0.0] - 2026-12-11

### Added
- MIT LICENSE file inside the package; real repository/issue-tracker/homepage metadata.

### Changed
- First stable release. The API surface below is SemVer-committed; breaking changes now require a major version bump.

## [0.1.0] - Unreleased

### Added
- `ViewportCase`: configurable test viewport (logical size, dpr, text scale, keyboard insets, safe-area padding) with the FU-UI-001 minimum matrix bundled.
- `pumpViewportCase`: harness that pumps a widget under the case's MediaQuery, exercises it, and fails with the case label on any captured layout exception (nothing swallowed).
- 11 widget tests proving: the matrix cases, keyboard-inset simulation reaching the tree, text-scale application, overflow capture with attribution, and non-blanket behavior (a 400-px child legitimately fits in landscape).
