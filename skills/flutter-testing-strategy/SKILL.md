---
name: flutter-testing-strategy
description: Establish or repair a Flutter project's test pyramid per FU-TEST-001 — unit/widget/integration/golden layers, deterministic fakes, exception-aware responsive checks, four-state result reporting. Use when a project has thin, flaky, or missing tests or when a new feature needs a test plan before implementation.
---

# Flutter Testing Strategy

## Mission

Give the host project an executable verification story proportionate to its actual risk: fast unit tests for logic, widget tests for layout and interaction (with captured exceptions), integration tests for critical journeys. Existing tests are strengthened, never weakened or deleted to make suites pass.

## Before editing

Inventory current tests (`test/`, `integration_test/`, goldens), CI steps, and flakiness indicators (arbitrary `Future.delayed`, time-of-day dependencies, network calls in unit tests). Run the existing suite and record exact results — including skipped tests and why they exist — before planning.

## Triggers

- New feature with no test plan.
- Suite below the project's own defensibility bar; flaky behavior; release about to ship with no evidence trail; a fix landed without regression coverage.

Excluded when: the user asks a one-off manual checking question.

## Workflow

1. Classify the project's risk surfaces: pure logic, UI behavior, integrations (API, store, platform channels), platform-only behaviors.
2. Assign each surface a minimum layer; name what a widget test will not prove (e.g., realistic OS text rendering) and which manual/device checks remain.
3. Design deterministic fakes/seams based on the project's own DI, not a new mocking framework unless approved.
4. For responsive surfaces, plan the FU-UI-001 matrix via flutter_universal_testing harness when available; otherwise document the matrix as manual steps.
5. Write tests before fixes for defect reports; after fixes, keep tests green on both old and new behavior (test-first regression demonstration).
6. Record every command with exact pass/fail/skip counts and SDK version.

## Approval gates

Adding test files: batch approval. Separately approved: adding test dependencies (mockito, integration_test runner wiring), enabling golden tooling, CI changes, changing existing tests' assertions (that is potentially weakening — needs diff-level review), any CI-tracked removal of a test.

## Deliverable

Test plan (surface → layer → cases); new/updated tests; exact results with the four states (passed/failed/skipped/not-applicable) and reasons; flakiness findings with evidence; remaining manual/device checklist; what was deliberately not covered.

## Verification and acceptance criteria

- Every new test asserts behavior, not implementation mechanics; at least one assertion would fail if the behavior regressed.
- No `Future.delayed`-based synchronization in new tests except with documented justification.
- The recorded result of the full suite after changes is included, exactly as the runner printed it.

## Known limitations

- Widget tests approximate, do not reproduce, real text shaping and platform gesture behavior.
- Golden tests are lossy for animations; use them for intentionally stable surfaces only.
