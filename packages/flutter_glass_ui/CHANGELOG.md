## 0.2.1 - 2026-12-13

- Documentation: full README with requirements, widget reference table,
  accessibility notes, runnable example, and links (the 0.2.0 archive shipped
  the short README).
- Metadata: `repository` now points at this package's folder in the monorepo,
  so pub.dev can verify the source location and award the pubspec points.

## 0.2.0 - 2026-12-13

- Added `GlassCard` for frosted-glass surfaces with blur, tint, border, and
  radius options.
- Added the `WindowSize` enum and breakpoint helpers for responsive layouts.
- `GlassButton` and `StatusBadge` now replace child semantics with their
  explicit label, so screen readers read one clear label instead of two.
- Expanded the test suite to 22 widget tests; analyzer clean.
- Raised the SDK floor to Dart 3.6 / Flutter 3.24.

## 0.1.0 - 2026-12-02

- Initial release with `GlassButton`, `PressableScale`, `StatusBadge`, and
  `AppBreakpoints`.
