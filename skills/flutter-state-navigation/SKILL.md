---
name: flutter-state-navigation
description: Audit and improve Flutter state management and routing against FU-STATE-001/002 — state ownership, async-state completeness, dispose discipline, route guards, deep links, restoration — without migrating the project's existing libraries. Use when screens misbehave after navigation, state leaks between screens, async data has missing states, or deep link handling is suspect.
---

# Flutter State and Navigation

## Mission

Make app state and navigation correct, testable, and lifecycle-safe within the project's chosen libraries (Provider, Riverpod, Bloc, GetX, ValueNotifier, Navigator, go_router…). The chosen libraries are facts, not problems.

## Before editing

Inventory dependencies to identify the actual state-management and routing stack. Read the async flows around the reported symptom: the container (notifier/bloc/provider), its subscription points, and the widgets that read it. Read route definitions and guard logic if navigation is in scope. Run baseline analyzer/tests and record exact results.

## Triggers

- Missing loading/empty/error treatment; stale state after navigation; rebuild storms; dispose/close crashes; guard or deep-link failures; state restoration gaps.

Excluded when: the user asks to change state-management library (out of scope; refer to flutter-architecture-audit for a planned migration under approval).

## Workflow

1. Classify the reported state against the flow's possible states — in-flight, success-with-data, success-but-empty, failure (recoverable info), stale-while-refresh — and list the ones the code cannot represent (FU-STATE-001.4).
2. Trace state ownership: who creates, mutates, listens, and disposes. Flag swapped owners, leaked listeners, and unawaited async work that mutates after disposal.
3. If navigation is in scope: trace guard evaluation timing, deep-link mapping, restoration, back behavior, and context-use-after-dispose in async callbacks.
4. Write the diagnosis first — the minimal failing widget or container test demonstrating the defect.
5. With approval: fix in the project's own idiom. No new libraries, no global rewrites. Keep fixes small and independently verifiable.

## Approval gates

Edits require explicit approval per batch. The following always require separate approval: adding/removing packages, changing route tables app-wide, enabling/disabling restoration, touching platform config (manifests, Info.plist), commits/pushes.

## Deliverable

State-machine map of affected flows; defects with file:line evidence; the minimal failing test (added with approval); applied fixes; exact test/analyzer output; coverage of which states are now exercised and which remain manual (device-only behaviors).

## Verification and acceptance criteria

- At least one automated test exercises each state class of each affected flow (or the impossible ones are listed with reasons, per FU-TEST-001's four-state rule).
- Widget tests run with exception capture on (`tester.takeException()`).
- No fix is justified as "the framework requires it" without citing the actual documented behavior of the current SDK release.

## Known limitations

- Race conditions spanning OS lifecycle (background kill, process death) need device testing; their absence is recorded, not asserted.
- GetX-specific lifecycle semantics differ from Provider; audit checks address the shared contracts only.
