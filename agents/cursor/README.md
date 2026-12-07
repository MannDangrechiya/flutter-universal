# Cursor adapter

Installs Flutter Universal routing as a Cursor **project rule**. Format verified against the official Cursor docs (Project rules in `.cursor/rules/*.mdc` with `description`/`globs`/`alwaysApply` frontmatter; plain `.md` files in that directory are ignored), checked 2026-12.

## Install

1. Make this repository available inside (or beside) your project, e.g. as `flutter-universal/`.
2. Copy `agents/cursor/flutter-universal-routing.mdc` into your project: `.cursor/rules/flutter-universal-routing.mdc`.
3. Edit the table's path prefix (`skills/...`) to point at your checkout of this repository, e.g. `flutter-universal/skills/...`.

## Behavior

- The rule fires on Dart/pubspec contexts (`globs`) and tells Cursor to read the matching canonical `SKILL.md`.
- Canonical content still lives in `skills/` — the rule routes, it does not duplicate rules.

## Untested here

No Cursor instance was driven by this repository's build process; file-reference behavior across repo boundaries (@-mentions) must be confirmed in a real workspace before this adapter can be promoted past EXPERIMENTAL.
