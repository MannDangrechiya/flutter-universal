---
name: flutter-performance-profiling
description: Profile and improve a Flutter app's startup time, frame rendering/jank, rebuild cost, memory, and asset/app-size behavior per FU-PERF-001, using measured before/after evidence from DevTools or test benchmarks. Use for slow screens, dropped frames, memory growth, or app-size regressions.
---

# Flutter Performance Profiling

## Mission

Turn a subjective performance complaint into a measured, reproduced, and fixed regression — with before/after numbers from the same tool, build mode, and device. Inventing improvements is forbidden.

## Before editing

Reproduce the complaint: run the affected flow under `flutter run --profile` with DevTools (timeline, frame chart, memory). Record numbers (frame build/raster times, memory cycles, startup ms) before touching any code. Identify the app's build mode and test device; numbers without that context are invalid.

## Triggers

- "Screen is slow", dropped-frame reports, memory growth over sessions, app-size increase, slow startup.

Excluded when: the complaint is about functional bugs or UI correctness (use other skills).

## Workflow

1. Instrument first: confirm the baseline measurement reproduces the complaint (a "slow screen" that profiles at 60fps needs product-level diagnosis, not micro-optimization).
2. Localize the cost with DevTools evidence: which frames miss budget, which widgets rebuild unexpectedly, which allocations grow.
3. Classify cause: build cost, layout/paint cost, overdraw, image decode, sync IO on the UI isolate, unbounded lists, animation doing layout work.
4. Propose the smallest change targeting the measured cause; predict its expected effect explicitly.
5. Apply with approval; re-measure with the identical setup; report both runs' numbers side by side, including null results (no improvement found is a valid outcome).
6. Where feasible, add a lasting check: benchmark test, golden build-cost snapshot, or a CI `flutter test --profile`-class measurement with recorded thresholds.

## Approval gates

Profiling is read-only. Any code change needs per-batch approval. Separately: dependency changes, asset pipeline changes, build-config changes (minify/shrink flags), CI additions.

## Deliverable

Reproduction steps and environment; baseline numbers; causal analysis with evidence; applied change; re-measurement numbers; delta honestly labeled (improved / unchanged / regressed); leftover risks and what requires device-class verification.

## Verification and acceptance criteria

- Before and after numbers come from the same measurement setup, same device class, same build mode.
- A claimed win includes the delta magnitude; no win is claimed from a diff within measurement noise or with no repeat run.
- Every suggested permanent guard is executable (a test or a documented manual step).

## Known limitations

- Emulator/every-frame analysis is approximate; claims are bounded to the measured environment.
- DevTools availability/behavior varies by Flutter version; verify against the tool that actually runs here.
