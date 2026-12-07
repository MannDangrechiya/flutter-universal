---
name: flutter-architecture-audit
description: Review a Flutter project's architecture against FU-ARCH-001/002 — boundaries, dependency direction, domain purity, layering, and migration readiness — and propose incremental, behavior-preserving improvements. Use when restructuring, reviewing module boundaries, or planning a legacy migration.
---

# Flutter Architecture Review

## Mission

Assess whether the project's structure serves its change patterns, using FU-ARCH-001 (boundaries, dependency inversion, ADRs) and FU-ARCH-002 (incremental migration, debt tracking). Do not impose a named architecture. Audit-first.

## Before editing

Run the flutter-discovery-audit skill or an equivalent inventory. Read the entry points, routing, state containers, repositories, and two or three feature modules end-to-end. Baseline `dart analyze` and the existing test suite; record exact results before proposing anything.

## Triggers

- "Review the architecture", pre-migration assessment, repeated feature-level conflicts, dependency-cycle symptoms.

Excluded when: the user wants an isolated bug fix with no structural questions.

## Workflow

1. Map the real dependency graph (imports, not comments). Note cross-feature reaches and any domain→data concreteness.
2. Locate business decisions inside widgets; locate parsing, persistence, or auth in the wrong layer.
3. Find ambient state that defeats test seams; find dispose/subscription leaks.
4. Check ADR coverage for the decisions that shaped the codebase.
5. Rank findings by change friction: what makes each next feature slow.
6. **Only then**, if the user authorizes edits: propose a step plan where every step compiles, keeps tests green, and can be abandoned. Create/record ADRs for adopted decisions. Add `fz-consider:` markers for recognized-but-deferred debt.

## Approval gates

Editing any file, adding packages, or creating ADRs requires one explicit approval per batch. Never restructure several features in one step. Never migrate state-management libraries as a side effect (FU-STATE-001).

## Deliverable

Findings (severity, file:line, evidence); the dependency map summary; a stepwise improvement plan with per-step verification commands; debt marker list; exact results of baseline checks.

## Verification and acceptance criteria

- Each claimed boundary violation is backed by an import or code citation that a reviewer can open.
- The proposed plan, executed step 1, ends with unchanged analyzer/test results except for the touched scope.
- No recommendation requires a migration of the state-management or navigation system unless the user explicitly requested it.

## Known limitations

- Import-graph analysis is textual; dynamic/reflective indirection is invisible.
- "Better" is judged against the project's own change patterns; recommend, never dictate.
