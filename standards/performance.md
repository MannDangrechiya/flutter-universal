# FU-PERF-001 — Performance engineering

## Core rule

Performance work is evidence-work. Before: profile. After: re-profile. A change without a measured before/after on the affected flow is a hypothesis, not an improvement, and MUST NOT be reported as a win.

## Requirements

1. Measurements MUST state the tool, build mode, device/emulator, and run count. Emulator numbers support only emulator claims; device claims need device evidence.
2. Startup: cold-start budget SHOULD be measured with `flutter run --profile` + DevTools timeline (native and Dart frames visible); blocking work at app init MUST be identified before adding more.
3. Jank: DevTools frame analysis is the source of truth for dropped frames. Fixes target causes (excess rebuilds, expensive builds, layout thrash, oversized raster caches, synchronous IO) — not symptoms.
4. Rebuild audit: widget-rebuild profiling (`debugProfileBuildsEnabled` under profile, or DevTools widget inspector) MUST scope the culprit subtree before refactors.
5. Memory: leaks are verified across a repeated open/close cycle: retained memory must return to baseline, not accumulate. Disposal / finalizer paths get explicit tests.
6. Lists: use lazy builders for unbounded collections, `itemExtent`/prototype where possible, avoid shrink-wrap or apply it knowingly; `ListView.builder` with eager children is a finding.
7. Decode cost: images should have declared decode/cache policy (cacheWidth/Height where applicable) for large assets; unscaled hero-size decodes are findings.
8. App size: size changes attributable to assets/dependencies SHOULD be recorded per release; splitting assets/lazy-loading fonts is preferred to deleting user-visible content.
9. Background work declared in the product (isolate parse, websocket keepalive) must show that it is not stealing jank budget on the UI isolate.
10. Benchmarks live in-repo and run in CI where feasible (`flutter test --profile`-based micro-benchmarks, or measured manually with recorded evidence where CIhardware cannot reproduce).

## Forbidden

- Claiming an improvement from a change without re-running the measurement.
- Comparing debug-build numbers between different machines to justify a change.
- Reporting emulator/frame numbers as if they prove device behavior.
