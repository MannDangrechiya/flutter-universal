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
