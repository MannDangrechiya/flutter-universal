---
name: flutter-discovery-audit
description: Inventory a Flutter/Dart project — SDK, architecture, state management, data, tests, CI, platforms — and produce an evidence-based read-only audit report with prioritized findings. Use before any other Flutter Universal skill or any refactoring work in an unfamiliar project.
---

# Flutter Discovery and Audit

## Mission

Establish what is actually true about a host project before anything else happens. This skill is audit-only: it never edits files, changes dependencies, or writes outside an explicitly requested report path. Mirrors the `flutter-universal inspect` / `flutter-universal audit` CLI contract.

## Before editing

This skill defines the discovery step; there is no editing phase. Do not proceed to another skill until this one's report exists.

## Triggers

- First contact with an unfamiliar repository.
- Before architecture, testing, security or performance work.
- On demand ("audit this project").

Excluded when: the user asks for a specific one-screen fix inside a project already audited in this session — reuse the existing report instead of re-auditing.

## Discovery workflow

1. **Environment**: `flutter --version --machine`, `dart --version`, `git status --porcelain` (uncommitted work must be flagged and treated as fragile).
2. **Project shape**: `pubspec.yaml` (name, SDK constraints, dependencies, declared platforms), `analysis_options.yaml` (lints — strictness level), presence of `l10n.yaml`, flavors, `melos.yaml`/workspace, monorepo nesting.
3. **Entry points and routing**: `lib/main*.dart`, router configuration, declared state-management libraries (taken from dependencies, not guessed).
4. **Data layer**: identified stores (drift/isar/hive/shared_preferences/sqflite/secure storage) and migration usage.
5. **Tests**: counts of `test/` vs `integration_test/`, goldens, CI workflows under `.github/workflows/`.
6. **Platform folders**: which of android/ios/web/windows/macos/linux exist vs. which are declared.
7. Mark every unobservable fact as **unknown**. Never infer an architecture from folder names alone (FU-CORE-001).

## Approval gates

None needed — the skill is read-only. If a follow-on fix is requested by another skill, that skill's gates apply.

## Deliverable

An audit report containing: observed project facts; unknowns; findings each with severity (blocker/major/minor/info), file:line evidence, and impact; recommended (not executed) changes; and prioritized next-skill recommendations.

## Verification and acceptance criteria

- Every finding cites a file (and line where applicable) that actually contains the cited evidence.
- At least one item in the report is explicitly unknown rather than inferred.
- Running the skill twice on the same tree produces the same facts section (deterministic facts).

## Known limitations

- Cannot execute project test suites by itself (test runs belong to the requesting workflow).
- Symlinked/generated code may skew file discovery; treat generated directories (`*.g.dart`, `build/`) as evidence-free.
- Git history is studied only when the host has git metadata.
