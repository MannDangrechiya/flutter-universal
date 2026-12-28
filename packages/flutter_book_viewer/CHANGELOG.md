## 0.3.0 - 2026-12-28

- Added `CollageTemplates.fiveUp()` and `CollageTemplates.sixUp()`.
- Fixed `PageIndicator` active dot pill geometry (`BoxShape.rectangle` +
  `BorderRadius.circular(size)`) and added `48x48` interactive touch targets +
  `Semantics` labels when `onTap != null`.
- Polished `example/lib/main.dart` with two-page spread + collages, added
  `screenshots/book_demo.png` to `README.md`, and removed redundant `lints` dep.
- Expanded widget tests (26/26 passing).

## 0.2.1 - 2026-12-13

- Documentation: full README with requirements, widget reference table, index
  rules, runnable example, and links (the 0.2.0 archive shipped the short
  README).
- Metadata: `repository` now points at this package's folder in the monorepo,
  so pub.dev can verify the source location and award the pubspec points.

## 0.2.0 - 2026-12-13

- Added `CollageGrid`, a `LayoutBuilder` + `Stack` grid that places children in
  normalized `CollageSlot` positions, with `aspectRatio` and `padding` options.
- Added `PageIndicator`, a wrapping row of page dots that never overflows: the
  active dot is highlighted and scaled up, and taps report the dot index.
- `BookFlipViewer`: two-page spreads, `initialPage`, caller-owned
  `PageController`, axis and physics options.
- `CollageSlot` now throws `ArgumentError` with a message that names the
  violated bound (the constructor is no longer `const`).
- Added 25 widget tests covering paging, spreads, slots, and the indicator.

## 0.1.0 - 2026-12-02

- Initial release with `BookFlipViewer`, `BookPageConfig`, and `CollageSlot`.
