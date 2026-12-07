# FU-UI-001 — Responsive layout and overflow resilience

## Goal

Build layouts that adapt to available constraints and remain usable across supported viewports, orientations, keyboard states, and text scaling settings. No finite test matrix can prove the absence of overflow for every possible configuration; claims must be bounded by tested cases.

## Layout requirements

- Prefer `LayoutBuilder` for component-level constraints and `MediaQuery.sizeOf(context)` for screen-level sizing.
- Avoid assuming a device model from width alone. Use available width, orientation, and interaction needs.
- Constrain reading and form content on wide screens; do not stretch every form to the full tablet width.
- In a `Row`, constrain flexible content where space is finite. Use `Expanded`/`Flexible` only when the parent provides bounded horizontal constraints.
- Use `Wrap` for collections of independent chips/tags that should flow to additional lines.
- Choose scrollable layouts for content that can exceed the viewport. Avoid unbounded nested scrollables.
- For lists/grids, prefer lazy builders for large or unbounded collections.
- Avoid fixed heights around text unless clipping is intentional and tested. Prefer minimum constraints and padding.
- Apply `maxLines`/ellipsis only when truncation is acceptable; wrap important content rather than hiding it.
- Do not mechanically wrap every `Column` or every `Row`; choose constraints based on layout intent.

## Insets, keyboard, and navigation

- Handle system bars, display cutouts, gesture areas, and keyboard insets at the correct scaffold/screen boundary.
- Avoid double-applying safe-area padding.
- Forms and modal sheets must remain reachable when the keyboard is visible.
- Bottom-pinned controls must account for system gesture insets and keyboard state.
- Dialog content that may exceed available height must be scrollable.
- Test predictive back and platform navigation behavior where applicable.

## Breakpoint guidance

Breakpoints are starting points, not device categories:
- Compact: below 600 logical pixels
- Medium: 600–839 logical pixels
- Expanded: 840 logical pixels and above

Use `LayoutBuilder` constraints when the component's available width differs from the full window width. Prefer max-cross-axis extents for responsive grids over hardcoded column counts.

## Verification matrix

At minimum, representative widget tests SHOULD include:
- 320×568 at text scaling 1.5
- 393×852 with keyboard/inset simulation for a form
- 800×1280
- 1280×800 landscape
- text scaling 1.8
- long localized strings and RTL where localization is supported

Tests must inspect Flutter test exceptions and overflow errors, not merely assert that a widget exists. Record any scenario that cannot be represented faithfully in a widget test and cover it with device/manual testing.

## Accessibility

Responsive behavior MUST preserve semantics, focus order, readable text, and adequate interactive target sizes. Do not solve overflow by disabling text scaling globally or shrinking text below usable sizes.
