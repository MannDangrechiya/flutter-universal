# Responsive templates

Copyable responsive assets, now implemented:

- [`../widget-test-scaffold.dart`](../widget-test-scaffold.dart) — responsive test scaffold wired to the FU-UI-001 matrix via `flutter_universal_testing` (the harness formerly planned here; its executable form lives in `packages/flutter_universal_testing`).
- [`../../packages/flutter_universal_testing/`](../../packages/flutter_universal_testing/) — the actual `ViewportCase` matrix and `pumpViewportCase` harness.

The original caution stands: review a template's assumptions (constraints, theme, navigation) before copying it into an app.
