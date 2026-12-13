# Cursor adapter

Installs Flutter Universal routing as a Cursor **project rule**. Format verified against the official Cursor docs (Project rules in `.cursor/rules/*.mdc` with `description`/`globs`/`alwaysApply` frontmatter; plain `.md` files in that directory are ignored), checked 2026-12.

## Install

1. Make this repository available inside (or beside) your project, e.g. as `flutter-universal/`.
2. Copy `agents/cursor/flutter-universal-routing.mdc` into your project: `.cursor/rules/flutter-universal-routing.mdc`.
3. Edit the table's path prefix (`skills/...`) to point at your checkout of this repository, e.g. `flutter-universal/skills/...`.

## Behavior

- The rule fires on Dart/pubspec contexts (`globs`) and tells Cursor to read the matching canonical `SKILL.md`.
- Canonical content still lives in `skills/` — the rule routes, it does not duplicate rules.

## End-to-end verification procedure (not yet executed)

Status: **NOT VERIFIED** (no live Cursor instance driven in this environment).

1. **Setup**: In a sample Flutter project, place this repo at `flutter-universal/` and copy `agents/cursor/flutter-universal-routing.mdc` to `.cursor/rules/flutter-universal-routing.mdc` (updating the `skills/...` path prefix if needed).
2. **Glob activation check**: Open a `.dart` file or `pubspec.yaml` in Cursor and open Agent/Chat.
   - Expected: Cursor attaches `flutter-universal-routing.mdc` as an active project rule.
3. **Cross-boundary skill lookup**: Ask: *"Audit this screen for responsive overflow issues."*
   - Expected: Cursor resolves and reads `flutter-universal/skills/flutter-zero-overflow-ui/SKILL.md` rather than improvising rules.
4. **Approval gate check**: Verify the agent runs a read-only audit first and requests explicit approval before modifying files.
5. **Pass criteria**: All 4 steps succeed in a live Cursor workspace; record the Cursor version and date in `agents/README.md` before promoting `FU-AI-002`.

## Update / removal

- **Update**: re-copy `agents/cursor/flutter-universal-routing.mdc` into
  `.cursor/rules/` (overwrite) and re-apply your path adjustment.
- **Removal**: delete `.cursor/rules/flutter-universal-routing.mdc`. No other
  Cursor state is created by this adapter.
