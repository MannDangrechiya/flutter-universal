# Examples

Examples demonstrate small, focused patterns rather than prescribing one universal application architecture.

## Implemented

- [`adaptive_form/`](adaptive_form/) — responsive login form implementing FU-UI-001 (840-px Expanded breakpoint, wide/narrow action layout, validation) with:
  - 4 behavior widget tests (layout, validation gating, submit flow), all passing;
  - 5 matrix widget tests driven by `flutter_universal_testing` across the full FU-UI-001 viewport matrix, all passing.

  Verified: `flutter analyze` clean, `flutter test` **9/9** (4 behavior + 5 matrix tests; see `docs/audits/` and `tools/verify_all.ps1`).

  ```bash
  cd examples/adaptive_form && flutter test
  ```

## Planned (directions preserved from the baseline)

- Responsive list/detail — after a stable layout package boundary justifies reusable primitives.
- Offline-first feature — with `flutter_universal_networking`-grade abstractions once the data standard (FU-DATA-001) has an implementation to demo.
- API error states — demonstrates the `Failure` contract from `flutter_universal_core` in UI flows.
- Accessible navigation — semantics-focused example with golden-free checks.
