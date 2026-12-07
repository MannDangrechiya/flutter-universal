# FU-UI-101 — Design systems, themes and component architecture

## Scope

Theme architecture, Material 3 / Cupertino support, dark and dynamic-color themes, reusable component design. Complements FU-UI-001 (responsive layout) and FU-A11Y-001 (accessibility).

## Requirements

1. Products claiming design consistency MUST define tokens (colors, typography, spacing, radii, elevation) in one discoverable place — `ThemeData` extensions, design-system constants or a package — and must not hardcode values ad hoc in widgets.
2. Widgets reference theme tokens, not raw values, unless the value is a deliberate, documented one-off (e.g., a brand-specific decorative element).
3. Dark mode: both modes MUST exist before one "counts". App colors MUST derive from `ColorScheme` (M3) rather than unrelated hex constants; hand-rolled palettes need documented reasons.
4. Dynamic color (Android M3 `dynamic_color`): when supported, vendor-derived palettes only seed the palette selection; accessibility contrast MUST still be validated after dynamic color resolution, not assumed.
5. Platform dialect (Material/Cupertino): a project MUST declare its dialect policy (Material-everywhere, adaptive, Cupertino-only) and apply it predictably; silently mixing idioms in one screen is a finding.
6. Component reuse: repeated visual patterns SHOULD be adopted into project components with documented APIs; components MUST NOT secretly depend on app state (pass everything via parameters), keeping them testable in isolation.
7. Design-system changes MUST run golden tests where the component is visually load-bearing; update goldens intentionally (verify diff visually, not by blindly auto-accepting).

# FU-UI-102 — States, feedback and interaction patterns

## Scope

Loading/empty/error/offline presentation, dialogs and bottom sheets, forms and validation, animation and custom painting.

## Requirements

1. Every data-driven surface MUST handle, or explicitly declare out-of-scope: first-load, empty, error, offline, and permission-denied states. A surface showing an eternal spinner is a finding.
2. Async action controls MUST prevent double-submission and reflect in-flight state (disabled state or overlay), and errors from failed actions MUST reach the user in localization-aware text.
3. Destructive/confidentiality-affecting dialogs MUST state consequences in text, not icon/color alone (ties to FU-A11Y-001).
4. Forms: validation MUST map to the domain's rules (shared between the widget layer and the submitting use case, so tests can target one source of truth). Error text appears per-field; screen-level submit errors don't hide field errors.
5. Animations: durations and curves come from the design tokens; motion SHOULD respect platform reduce-motion settings (`MediaQuery.disableAnimations`) and MUST NOT be the sole carrier of information.
6. Custom painting: painters MUST declare their repaint-bounding behavior. `CustomPainter` instances that rebuild on every frame without `repaint` reasons are findings.
7. Haptics/sound: feedback channels SHOULD be opt-out-able and must not be the only signal of a result.
