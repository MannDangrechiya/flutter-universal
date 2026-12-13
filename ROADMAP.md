# Roadmap

This roadmap is directional, not a promise of delivery dates. Each milestone must have acceptance criteria and evidence before being marked complete.

## 0.1.0 — Foundation (done)

- [x] Define scope, license, and agent-neutral principles.
- [x] Establish repository layout.
- [x] Document architecture and contribution expectations.
- [x] Define initial engineering standards.
- [x] Add the first responsive UI skill specification.
- [x] Create the public GitHub repository.
- [ ] Configure branch protections.
- [x] Add maintainers, issue labels, and release process.

**Exit criteria:** repository structure is reviewed, docs are internally consistent, and project ownership/repository settings are configured.

## 0.2.0 — Core skills

- [x] Architecture discovery and audit
- [x] Responsive UI and accessibility
- [x] State management and navigation
- [x] API/networking and error handling
- [x] Testing strategy and code quality
- [x] Agent adapters that reference canonical skills

**Exit criteria:** each skill has scope, prerequisites, safe workflow, output contract, verification steps, and known limitations.

## 0.3.0 — Reusable packages

- [x] `flutter_universal_core`: shared diagnostics/contracts only where a stable API is justified
- [ ] `flutter_universal_layout`: adaptive layout primitives and helpers (deferred per FU-PKG-003; `flutter_glass_ui` covers `WindowSize` breakpoints)
- [x] `flutter_universal_testing` (provisional `flutter_universal_test`): test utilities and viewport harnesses

**Exit criteria:** packages have documented APIs, tests, supported SDK ranges, examples, and pub.dev readiness review. Package names are provisional.

## 0.4.0 — CLI and project audit

- [x] Project inventory and SDK detection
- [x] Read-only audit report
- [x] Skill recommendation based on detected project characteristics
- [x] Explicitly approved fix planning
- [x] Machine-readable JSON report

**Exit criteria:** CLI defaults to read-only, has tests, handles unknown project configurations safely, and never silently edits files.

## 0.5.0 — Verification and CI

- [x] Formatting and analyzer checks
- [x] Unit/widget/integration test templates
- [x] Responsive viewport matrix
- [ ] Dependency and secret scanning
- [x] GitHub Actions reusable workflows

**Exit criteria:** checks run on supported CI runners and report platform coverage accurately.

## 0.6.0 — Platform engineering

- Android and iOS build/release guidance
- Web and desktop compatibility matrix
- Permissions and native integration guidance
- App signing and release safety
- Store submission checklists

**Exit criteria:** platform-specific instructions are validated on actual supported toolchains; unsupported capabilities are clearly called out.

## 1.0.0 — Stable platform

- Stable package APIs and CLI contracts
- Versioned standards and migration policy
- Compatibility matrix
- Complete documentation and examples
- Security and release review
- Reproducible release artifacts

## Ongoing

- Localization and RTL
- Offline-first architecture
- Firebase integrations
- Payments and commerce patterns
- Background work and notifications
- Image/video performance
- Analytics and crash reporting
- Enterprise modularization

## Package feature roadmap (post-0.2.0)

Ideas for the six `packages/` libraries. Nothing here is built yet; each item
needs a registry entry (`PLANNED`) with acceptance criteria and object code
before work starts.

### `dart_core_toolkit`

- `Money` arithmetic (`+`, `-`, `*`), parsing from decimal strings, and
  formatting with grouping separators (no `intl` dependency).
- `Result.fold`, `map`, `mapAsync`, and `flatMap` for chains that stay typed.
- Region-aware `PhoneValidator` metadata (country code to national format,
  minimum/maximum length) instead of one shared rule set.
- `AppLogger` sinks: file, in-memory ring buffer, and a forwarding sink, so apps
  can plug their own backend without changing call sites.
- `AppException` JSON round-trip for API error payloads.

### `dart_api_response_kit`

- `RetryPolicy` jitter, `Retry-After` header support, and cancellation tokens.
- Adapters for `package:http` and Dio in optional companion packages, so the
  core stays dependency-free.
- Bridge types between `ApiException` and `flutter_universal_core`'s `Failure`.
- Typed `ApiResponse<T>` helpers (`map`, `whenOk`, `whenError`).

### `flutter_glass_ui`

- `GlassSheet`, `GlassDialog`, `GlassNavBar`, and a glass app bar.
- Gradient and tint presets, plus a theme extension for one-place tuning.
- Adaptive glass quality: reduce blur on low-end devices and honor
  reduce-transparency and reduce-motion settings.
- RTL-aware shadows and borders; contrast check against the tinted background.
- Golden tests for the glass surfaces at 1.0x / 1.5x / 2.0x text scale.

### `flutter_book_viewer`

- Real page-curl / flip animation behind the existing `BookFlipViewer` API.
- Pinch-zoom and pan on a page, with double-tap zoom.
- Thumbnail strip and jump-to-page control next to `PageIndicator`.
- RTL page order and spread parity control (first page left or right).
- Drag-and-drop rearrangement of `CollageGrid` slots with a saved layout.
- Image preloading and decoded-image cache for large photo books.
- Reduce-motion path: cross-fade instead of flip.

### `flutter_universal_testing`

- Contrast-ratio assertions and a golden-screenshot helper on top of the
  viewport matrix.
- `semantics` snapshot helper to catch missing labels in one call.

### Cross-package

- One `flutter_universal_flags` style entry point that exports a consistent,
  documented API surface for apps that want several packages together (only if
  a concrete reuse case is documented, per FU-PKG-003).

## Platform expansion (registry-tracked)

All expansion work is tracked in `registry/capabilities.yaml` (see `docs/REGISTRY.md` for status semantics). The phase order is defined in `docs/audits/phase-0-preservation-report.md` §8 entry checklist and the expansion brief: preservation audit → registry → standards → skills → packages → CLI → CI → adapters → examples → validation → docs → release readiness. Status changes in the registry are the completion record for this roadmap; planned items must not be marked done here without a registry status promotion.
