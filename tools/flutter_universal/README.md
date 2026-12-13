# flutter-universal CLI

Read-only project discovery and audit for Flutter/Dart projects. **It never modifies a project.** The only write the CLI can perform is to an explicitly passed `--out <file>` path.

## Install/run (from this repository)

```bash
cd tools/flutter_universal
dart pub get
dart run bin/main.dart --help
```

Global activation (`dart pub global activate --source path tools/flutter_universal`) works the same way; publishing is not authorized yet.

## Commands

| Command | Behavior |
|---|---|
| `doctor` | Read-only project auditor: combines SDK checks, `ProjectFacts`, and static Dart source scanning across Responsive UI (`FU-RESP-*`), Accessibility (`FU-A11Y-*`), Forms & Keyboard (`FU-FORM-*`), and Testing (`FU-TEST-*`), distinguishing `confirmed` vs `potential_risk` with `file:line` locations. |
| `fix` | Guided fix & scaffolding engine: dry-run unified diff preview by default; `--apply` writes safe patches (`FU-A11Y-001`, `FU-FORM-002`) and test/CI scaffolds (`FU-TEST-002`, `FU-ENV-003`) with `.flutter_universal_backup/` + `--revert` and optional `--verify`. |
| `inspect` | Prints observed project facts: name, SDK constraints, platform folders, analysis config, test counts, CI/l10n presence. `--format json` supported. |
| `audit` | Prioritized text audit: findings with severity + evidence paths, unknowns listed explicitly, checks with four-state results. Exit `1` when a blocker finding exists. |
| `report` | Same engine, JSON output (or `audit --format json`). |
| `skills` | Lists the skills catalog from `skills/` (or `--root`); `--show <name>` prints one. |
| `validate` | Structural validation of `registry/capabilities.yaml` (IDs, statuses, dependency graph incl. cycle detection); `--skills-root` enumerates skills too. |

## Options (shared)

- `-p, --project <dir>` — target directory (default: current).
- `--format text|json`
- `--out <file>` — only write path for `doctor`/`audit`/`report`.
- `--category all|env|responsive|a11y|forms|testing` — filter `doctor` findings.
- `--no-env` — skip `flutter`/`dart --version` probes in `doctor`.
- `--rule <id>` / `--apply` / `--no-backup` / `--revert` / `--verify` — `fix` options.
- `--root <dir>` / `--registry <file>` / `--skills-root <dir>`

## Exit codes

`0` ok · `1` audit found blockers · `64` usage error · `66` input/IO error.

## Design guarantees

1. **Read-only by default** — inspecting opens files; nothing else is written.
2. **No fabrication** — unestablishable facts surface as `unknowns` with a reason; audit-only means we also never *run* the project's test suites (that belongs to verification workflows).
3. **Deterministic output** — sorting is explicit; no wall-clock fields in default reports.
4. **Schema-validated registry** — `validate` mechanically checks the capability ID grammar, status vocabulary, and dependency graph.

## Verification

```bash
cd tools/flutter_universal
dart format --set-exit-if-changed .
dart analyze   # expect: No issues found!
dart test      # expect: All tests passed! (29 tests)
```

## Known limitations

- Dependencies are inspected by name/version-declared; transitive resolution needs `pubspec.lock` awareness (planned, not implemented).
- On Windows, a Git-Bash-style `/tmp` path passed to `--out` may not resolve inside the Dart process; use a real Windows path there.
- `doctor` shells out to `flutter`/`dart`; a missing toolchain is reported as "not found", never guessed.
- Architecture-pattern detection is limited to dependency names (e.g., multiple state-management families); folder-name heuristics are deliberately NOT used (FU-CORE-001).
