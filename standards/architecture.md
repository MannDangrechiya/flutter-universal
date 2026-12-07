# FU-ARCH-001 — Architecture selection and domain boundaries

## Scope

Applies to new Flutter projects and to incremental refactors of existing ones. This standard deliberately does **not** mandate a single architecture. It defines decision rules, boundaries, and documentation duties that hold across clean architecture, feature-first, layered, domain-driven, and modular approaches.

## Requirements

1. A project MUST be able to state, in its docs, the chosen architecture and the reasoning. Where no explicit choice exists, that fact MUST be reported as an unknown, not guessed.
2. Domain and presentation code MUST NOT depend on the data layer's concrete implementations; business rules SHOULD survive swapping data sources.
3. Fluctuating concerns (network, persistence, platform services) MUST live behind abstractions owned by the consuming side (dependency inversion). The abstraction belongs to the caller, not the implementation.
4. Features SHOULD be horizontally bounded: a feature's widgets may not reach into another feature's private widgets, state, or repositories except through declared shared APIs.
5. Dependency injection MUST be explicit and inspectable. Ambient-global singletons that bypass test seams SHOULD be avoided; where they exist, tests MUST still be able to substitute fakes.
6. Cross-cutting primitives (result types, failure models, logging contracts) MUST NOT depend on state-management or DI choices, so they remain portable across projects.
7. Each significant structural decision SHOULD be recorded as an Architecture Decision Record (format: context, decision, status, consequences). ADRs are append-only; superseding an ADR links to its successor.
8. Migration work MUST be incremental and behavior-preserving per step: each step compiles, passes unchanged tests, and can be abandoned safely (strangler-fig approach over big-bang rewrites).
9. Technical debt MUST be tracked where it can be found, not hidden: agreed markers (e.g., `// fz-consider:`) SHOULD be harvestable mechanically.

## Anti-patterns that the audit treats as findings

- "Rules" enforced by architecture-by-folder-name alone (folders named `domain/` containing HTTP calls).
- State-management library leaking into domain rules.
- Widget code containing parsing, persistence, or auth decisions.
- Circular feature dependencies that force god-imports.
- "Clean architecture" with all layers defined in one file.

## Verification

- Architecture review skill walks the actual import graph; findings cite file:line evidence.
- Reusable primitives verify by unit tests without any Flutter binding (`flutter_universal_core` rule).
- Migration steps verify by re-running the untouched existing test suite after each increment.
