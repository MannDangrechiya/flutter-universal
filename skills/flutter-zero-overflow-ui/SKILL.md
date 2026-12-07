---
name: flutter-zero-overflow-ui
description: Audit and improve Flutter layouts for responsive behavior, overflow resilience, accessibility text scaling, keyboard insets, and safe areas. Use when building or reviewing screens, forms, dialogs, bottom sheets, navigation, or adaptive layouts.
---

# Flutter Zero-Overflow UI

## Mission

Improve the target Flutter UI so it adapts to available constraints and remains usable across the project's declared platforms and tested viewport matrix. Never promise universal zero-overflow based on a limited test set.

## Before editing

1. Inspect `pubspec.yaml`, SDK constraints, `analysis_options.yaml`, app entry points, routing, theme, and existing responsive helpers.
2. Identify the target screen(s), supported platforms, state-management approach, and existing design conventions.
3. Inspect the full widget tree around the reported layout issue.
4. Run or record the baseline analyzer/tests where practical.
5. Report findings before making broad changes. If the user requested an audit only, do not edit.

## Layout workflow

- Use `LayoutBuilder` for local available constraints; use `MediaQuery.sizeOf` for window-level decisions.
- Check every `Row` for unbounded or competing children. Use `Expanded`/`Flexible` only when constraints are bounded. Consider `Wrap` for independent chips.
- Check `Column` content for viewport overflow. Choose a scroll view, lazy list, slivers, or bounded flex layout according to the interaction.
- Check nested scrollables and shrink-wrap costs. Avoid eager construction for large lists.
- Check text-bearing fixed heights. Prefer minimum constraints and padding; preserve readable wrapping.
- Use ellipsis only when truncation is acceptable and full content remains available when necessary.
- Handle top/bottom system insets once at the correct boundary.
- Ensure keyboard-open forms and modal sheets keep fields and actions reachable.
- Check dialogs and bottom sheets under compact height and landscape.
- Do not add `SafeArea` indiscriminately or double-count padding.

## Accessibility workflow

- Preserve system text scaling; test at 1.0x, 1.3x, 1.5x, and 1.8x.
- Check semantics, focus order, touch target size, contrast, and long strings.
- Check RTL if the app supports localized RTL languages.
- Never fix overflow by globally reducing text size or disabling accessibility scaling.

## Suggested test matrix

Use project-appropriate widget tests for:
- 320×568 at 1.5x text scale
- 393×852 with keyboard inset simulation
- 800×1280
- 1280×800 landscape
- 1.8x text scale
- long labels and localized strings

Use `tester.takeException()` and inspect Flutter test output for layout exceptions. Where widget tests cannot model a platform behavior faithfully, add a manual/device test step.

## Approval gates

Do not silently:
- redesign unrelated screens;
- change global text scaling;
- replace the app's navigation or state-management system;
- add dependencies;
- change platform configuration;
- commit, push, publish, or deploy.

Ask for explicit approval before those actions.

## Deliverable

Report:
- screens/files inspected;
- concrete overflow and accessibility findings;
- changes made (if approved);
- tests and exact results;
- viewport/text-scale combinations covered;
- untested platform behavior and remaining risks.
