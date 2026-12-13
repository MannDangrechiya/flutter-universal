# Flutter Universal v1.1.0 — Architecture & Proposal (`flutter_universal doctor`)

**Status:** Proposed (Draft for Review — **No implementation yet**)  
**Target Release:** `v1.1.0`  
**Scope:** Read-only project auditing (`flutter_universal doctor`) building on `v1.0.0`

---

## 1. Executive Summary

Flutter Universal `v1.0.0` established:
- **Core contracts (`packages/flutter_universal_core`):** `AuditReport`, `Finding`, `Severity`, `UnknownFact`, and `Evidence`.
- **Testing utilities (`packages/flutter_universal_testing`):** Viewport/responsive test harnesses.
- **CLI (`tools/flutter_universal`):** `inspect`, `audit`, `report`, `skills`, `validate`, and a minimal `doctor` command that currently only prints `flutter --version --machine` and `dart --version`.
- **Canonical skills (`skills/`):** 10 workflow skills including `flutter-zero-overflow-ui`, `flutter-architecture-audit`, and `flutter-testing-strategy`.

Currently, `AuditEngine` (`tools/flutter_universal/lib/src/audit.dart`) only inspects `ProjectFacts` (pubspec, `analysis_options.yaml`, test file counts, CI workflows, dependencies, and platform directories) and does not inspect Dart/Flutter source files.

**v1.1.0 upgrades `flutter_universal doctor` into a unified, strictly read-only Project Auditor** that combines:
1. Environment & SDK verification (existing `doctor` behavior),
2. Project configuration & inventory (`ProjectFacts` + `AuditEngine`), and
3. Static source-code inspection for **Responsive UI**, **Accessibility**, **Forms & Keyboard Resilience**, and **Testing Coverage** — with exact `file:line` locations, confidence classification (**Confirmed** vs. **Potential Risk**), actionable recommendations, and mapped canonical skills.

---

## 2. Roadmap Context

| Version | Main Objective | Status |
|---|---|---|
| **v1.0.0** | Stable platform, packages, CLI inventory/audit, skills, CI | Released |
| **v1.1.0** | `flutter_universal doctor` — read-only project auditing | **This proposal** |
| **v1.2.0** | Guided fixes — preview, approve, apply, and verify patches | Planned |
| **v1.3.0** | Deep accessibility auditing and testing | Planned |
| **v1.4.0** | Forms, dialogs, and keyboard-resilience auditing | Planned |
| **v1.5.0** | Advanced responsive testing and CI integration | Planned |

> **Note:** `v1.1.0` lays the detection, reporting, and confidence-classification foundation so `v1.2.0` can attach safe, reviewable patch generators to well-defined rule IDs.

---

## 3. Architecture & Layer Integration

Per [ARCHITECTURE.md](ARCHITECTURE.md), `v1.1.0` preserves strict separation of concerns and avoids duplicating existing `v1.0.0` capabilities:

```text
tools/flutter_universal (CLI)
 ├── bin/main.dart                 -> `doctor` command orchestration & flags
 ├── lib/src/project_facts.dart    -> SDK, pubspec, platform, test file inventory (existing)
 ├── lib/src/audit.dart            -> Config-level AuditEngine (existing)
 ├── lib/src/source_scanner.dart   -> [NEW] Bounded, read-only Dart source walker
 ├── lib/src/rules/                -> [NEW] Category rule packs (responsive, a11y, forms, testing)
 └── lib/src/doctor_report.dart    -> [NEW] Unified text & JSON renderer
        │
        ▼ uses additive contracts from
packages/flutter_universal_core
 └── lib/src/report.dart           -> Finding (plus optional ruleId, category, confidence, skill)
        │
        ▼ maps findings to
skills/                            -> Canonical remediation guides (e.g. flutter-zero-overflow-ui)
```

### Design Principles
1. **No architecture lock-in:** Works on any Flutter/Dart project regardless of state management (`provider`, `riverpod`, `bloc`, `getx`, `setState`) or router (`go_router`, `auto_route`, `Navigator`).
2. **Additive core contracts:** `flutter_universal_core` `Finding` and `AuditReport` remain backward-compatible with `v1.0.0` consumers; new metadata fields are optional with safe defaults.
3. **No AST runtime execution:** `v1.1.0` uses static inspection (Dart `analyzer` AST parsing or deterministic token/structural scanning without running `build_runner` or user code). *Decision point for implementation:* prefer `package:analyzer` (lightweight parse-only `parseString`) for accurate `file:line` AST spans without false positives from comments/strings, while keeping `flutter_universal` dependency footprint minimal.
4. **Honest uncertainty:** Static analysis cannot prove every runtime layout overflow or keyboard occlusion. Every finding MUST declare whether it is a **Confirmed** issue or a **Potential Risk**.

---

## 4. Command Design (`flutter_universal doctor`)

### 4.1 CLI Interface & Flags

```text
flutter_universal doctor [options]
```

| Flag | Default | Description |
|---|---|---|
| `-p, --project <dir>` | `.` (cwd) | Target Flutter/Dart project directory. |
| `--format <text\|json>` | `text` | Human-readable summary or machine-readable JSON. |
| `--out <file>` | (stdout) | Write JSON report to `<file>` (the CLI's **only** write path). |
| `--category <name>` | `all` | Filter by `all`, `env`, `responsive`, `a11y`, `forms`, `testing`. |
| `--no-env` | `false` | Skip `flutter`/`dart --version` subprocess checks (useful in offline/sandboxed CI). |
| `--workspace` | `false` | (Optional monorepo) Audit packages recursively under `-p`. |

### 4.2 Backward Compatibility with `v1.0.0`
- Running `flutter_universal doctor` in a directory **without** `pubspec.yaml` still outputs the Flutter/Dart environment check and exits cleanly with an `UnknownFact` / blocker note on the missing project, rather than crashing.
- Existing commands (`inspect`, `audit`, `report`, `skills`, `validate`) remain unchanged and preserve their exact `v1.0.0` contracts and exit codes.

### 4.3 Exit Codes
- `0`: Doctor completed (even when findings exist, matching standard `doctor` behavior, unless `--strict` is added later).
- `64`: Invalid CLI arguments (`ArgParserException` / `CliInputError`).
- `66`: Unreadable `--project` path or `--out` write failure (`FileSystemException`).

### 4.4 Human-Readable Output Sketch

```text
Flutter Universal doctor — my_flutter_app
=========================================
Environment: Flutter 3.x.x (stable) | Dart 3.x.x
Project:     my_flutter_app (sdk: >=3.6.0 <4.0.0, state: riverpod, platforms: android, ios)

[RESPONSIVE UI] (2 potential risks)
  ⚠ [minor][potential_risk] Fixed-width Container may overflow on narrow viewports
    Location: lib/features/home/card.dart:42
    Evidence: Container(width: 420, ...) without ConstrainedBox/LayoutBuilder
    Fix:      Use constraints or Flexible/Expanded inside Row/Column.
    Skill:    flutter-zero-overflow-ui

[ACCESSIBILITY] (1 confirmed, 1 potential risk)
  ✖ [major][confirmed] IconButton missing tooltip or semantic label
    Location: lib/features/home/app_bar.dart:18
    Evidence: IconButton(icon: Icon(Icons.settings), onPressed: ...) without tooltip
    Fix:      Add `tooltip: 'Settings'` (or wrap in Semantics).
    Skill:    flutter-zero-overflow-ui

[FORMS & KEYBOARD] (1 potential risk)
  ⚠ [minor][potential_risk] Form/TextField inside non-scrollable Column
    Location: lib/features/auth/login_page.dart:55
    Evidence: Column containing TextFormField without SingleChildScrollView/ListView ancestor
    Fix:      Wrap form body in SingleChildScrollView or use ListView with keyboardDismissBehavior.
    Skill:    flutter-zero-overflow-ui

[TESTING] (1 confirmed)
  ✖ [major][confirmed] No widget tests cover tablet or large text-scale viewports
    Location: test/
    Evidence: 4 test files found; 0 references to MediaQuery textScaler or tablet/landscape sizes
    Fix:      Add viewport matrix tests using flutter_universal_testing.
    Skill:    flutter-testing-strategy

Summary: 2 confirmed issues, 3 potential risks, 1 unknown
```

---

## 5. Detection Rules & Confidence Model

### 5.1 Confirmed vs. Potential Risk
Every rule explicitly classifies its output:
- **`confirmed`**: Deterministically provable from configuration or AST (e.g., missing `analysis_options.yaml`, `IconButton` missing both `tooltip` and `Semantics` wrapper, zero test files in `test/`, `SingleChildScrollView` missing when `TextFormField` is inside a `Column` with `MainAxisSize.max` and no `Expanded`/`Flexible` scroll).
- **`potential_risk`**: Static heuristic that depends on runtime constraints, parent widgets, or data length (e.g., hardcoded `Container(width: 400)` might be inside a horizontal scroll view or desktop-only route; `Row` with multiple `Text` children without `Expanded`/`Flexible` might fit short strings).

### 5.2 Initial `v1.1.0` Rule Catalog

| Rule ID | Category | Confidence | What It Detects | Recommended Skill |
|---|---|---|---|---|
| `FU-ENV-001` | `env` | `confirmed` | Missing/unparsable `pubspec.yaml` or missing SDK constraints | `flutter-discovery-audit` |
| `FU-ENV-002` | `env` | `confirmed` | Missing `analysis_options.yaml` or `flutter_lints` | `flutter-architecture-audit` |
| `FU-RESP-001` | `responsive` | `potential_risk` | Hardcoded large fixed `width`/`height` (`>= 300` or `SizedBox`/`Container`) | `flutter-zero-overflow-ui` |
| `FU-RESP-002` | `responsive` | `potential_risk` | `Row` containing `Text` children without `Expanded`/`Flexible` | `flutter-zero-overflow-ui` |
| `FU-RESP-003` | `responsive` | `potential_risk` | `GridView.count` with fixed `crossAxisCount` and no `LayoutBuilder`/`MediaQuery` | `flutter-zero-overflow-ui` |
| `FU-A11Y-001` | `a11y` | `confirmed` | `IconButton` without `tooltip` (and no direct `Semantics` label) | `flutter-zero-overflow-ui` |
| `FU-A11Y-002` | `a11y` | `potential_risk` | `GestureDetector`/`InkWell` on non-button without `Semantics` | `flutter-zero-overflow-ui` |
| `FU-A11Y-003` | `a11y` | `potential_risk` | `Image` / `Image.asset` / `Image.network` without `semanticLabel` | `flutter-zero-overflow-ui` |
| `FU-FORM-001` | `forms` | `potential_risk` | `TextField`/`TextFormField` inside `Column` without scrollable ancestor | `flutter-zero-overflow-ui` |
| `FU-FORM-002` | `forms` | `potential_risk` | `AlertDialog`/`Dialog` content with `Column` and no `SingleChildScrollView` | `flutter-zero-overflow-ui` |
| `FU-TEST-001` | `testing` | `confirmed` | Zero unit/widget tests in `test/` | `flutter-testing-strategy` |
| `FU-TEST-002` | `testing` | `confirmed` | Tests exist, but no multi-viewport or text-scale coverage detected | `flutter-testing-strategy` |

### 5.3 Core Model Extension (`flutter_universal_core`)
In `packages/flutter_universal_core/lib/src/report.dart`:
- Add `enum FindingConfidence { confirmed, potentialRisk }`.
- Add optional fields to `Finding`:
  - `String? ruleId` (e.g. `'FU-RESP-001'`)
  - `String? category` (e.g. `'responsive'`, `'a11y'`, `'forms'`, `'testing'`, `'env'`)
  - `FindingConfidence confidence` (defaults to `FindingConfidence.confirmed` for backward compatibility)
  - `String? skill` (canonical skill name, e.g. `'flutter-zero-overflow-ui'`)
  - `String? evidenceSnippet` (short single-line code/config excerpt)
- `AuditReport.toJson()` includes `"schemaVersion": "1.1.0"` and serializes new fields when present.

---

## 6. Security & Safety Boundaries

1. **Strictly read-only:** `doctor` MUST NEVER modify any file in `--project`. The only file write allowed is `--out <path>` when explicitly passed by the user.
2. **No arbitrary code execution:** Never invoke `flutter test`, `flutter build`, `dart run`, or `build_runner` inside the target project during `doctor`. Only `flutter --version --machine` and `dart --version` (unless `--no-env` is set) are executed as read-only tool probes.
3. **Bounded traversal:** Skip `.dart_tool/`, `build/`, `.git/`, `ios/Pods/`, `android/.gradle/`, and symlinks escaping `--project`. Enforce a per-file size cap (e.g. 1 MB) so generated/minified files cannot stall the CLI.
4. **No secret leakage:** Never read `.env`, `key.properties`, `*.jks`, `GoogleService-Info.plist`, or `google-services.json` content into reports or `evidenceSnippet`.
5. **Deterministic output:** Exclude wall-clock timestamps from default text/JSON output unless explicitly requested, keeping CI diffs and golden tests deterministic.

---

## 7. Test Strategy

1. **Core Contract Tests (`packages/flutter_universal_core/test/`):**
   - Verify `FindingConfidence` serialization and backward compatibility of `Finding` / `AuditReport.toJson()`.
2. **Rule Unit Tests (`tools/flutter_universal/test/rules/`):**
   - Positive and negative AST/source test cases for each `FU-*` rule (ensuring comments and string literals do not trigger false positives).
   - Verify `confirmed` vs. `potential_risk` classification.
3. **Fixture Project Integration Tests (`tools/flutter_universal/test/`):**
   - Run `doctor` against synthetic fixture projects (clean project, responsive-risk project, forms/a11y-risk project, missing-pubspec directory) with `--no-env`.
   - Assert exact `file:line` locations, JSON schema validity, and deterministic text output.
4. **Read-Only Guarantee Test:**
   - Snapshot file mtimes/hashes of a fixture project before and after `flutter_universal doctor` and assert zero mutations.
5. **Regression Verification:**
   - Run existing `tools/verify_all.ps1` / `tools/verify_all.sh` to confirm all `v1.0.0` packages and CLI commands pass with zero regressions.

---

## 8. Version Compatibility

- **Dart SDK:** `>=3.6.0 <4.0.0` (matches `tools/flutter_universal/pubspec.yaml` and `packages/flutter_universal_core/pubspec.yaml`).
- **Packages:** `flutter_universal_core` bump `0.1.0` -> `0.2.0` (or minor additive bump, no breaking changes to existing constructors).
- **CLI JSON Schema:** `schemaVersion: "1.1.0"` — additive fields only; `v1.0.0` JSON keys (`projectName`, `facts`, `unknowns`, `findings`, `evidence`) remain intact.
- **Zero forced host dependencies:** Host Flutter projects do **not** need to add `flutter_universal_core` or `flutter_universal_testing` to `pubspec.yaml` to run `flutter_universal doctor`.

---

## 9. Phased Implementation Plan (After Proposal Approval)

1. **Phase 1 — Core Schema Extension:** Add `FindingConfidence` and optional `ruleId`, `category`, `confidence`, `skill`, `evidenceSnippet` to `flutter_universal_core` + unit tests.
2. **Phase 2 — Bounded Source Scanner:** Implement `source_scanner.dart` (safe directory walk, ignore rules, file size cap, line-number mapping).
3. **Phase 3 — Rule Packs (`FU-RESP-*`, `FU-A11Y-*`, `FU-FORM-*`, `FU-TEST-*`):** Implement rules with `confirmed` vs. `potential_risk` precision + unit tests.
4. **Phase 4 — Unified `doctor` Command & Renderers:** Wire `doctor` in `bin/main.dart` with `--project`, `--format text|json`, `--out`, `--category`, `--no-env`, and `--workspace`.
5. **Phase 5 — Fixture Tests, Docs & Full Verification:** Add fixture tests, update `docs/GETTING_STARTED.md` and `ROADMAP.md`, and run `verify_all`.

---

## 10. Acceptance Criteria for `v1.1.0`

- [ ] `flutter_universal doctor` runs read-only on any Flutter/Dart project and reports Environment, Project Facts, Responsive UI, Accessibility, Forms & Keyboard, and Testing findings.
- [ ] Every source-level finding includes exact `file:line`, `severity`, `confidence` (`confirmed` or `potential_risk`), `evidence`, `recommendation`, and `skill`.
- [ ] Both `--format text` and `--format json` are deterministic and tested.
- [ ] `--out <file>` writes valid JSON without modifying any other file in the target project.
- [ ] All existing `v1.0.0` CLI commands (`inspect`, `audit`, `report`, `skills`, `validate`) and package tests continue to pass.
- [ ] `dart analyze` and `dart test` pass across `packages/flutter_universal_core` and `tools/flutter_universal`.
