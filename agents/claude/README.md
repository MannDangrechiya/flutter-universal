# Claude Code adapter

Installs Flutter Universal skills into Claude Code as **Agent Skills**. Format verified against the official docs (https://code.claude.com/docs/en/skills, checked 2026-12); see agents/README.md for the honesty table.

## What Claude Code expects

- Project skills: `.claude/skills/<skill-name>/SKILL.md` in the repository.
- Personal skills: `~/.claude/skills/<skill-name>/SKILL.md`.
- `SKILL.md` needs YAML frontmatter `name` (lowercase letters, numbers, hyphens) and a `description` so Claude knows when to use the skill. Unknown frontmatter fields are ignored without error.
- A skill folder may contain additional files, but our canonical skills are single-file by design.

## Install (recommended: clone this repo, then copy)

```bash
git clone <this-repository> flutter-universal
mkdir -p .claude/skills
cp -r flutter-universal/skills/<skill-name> .claude/skills/
```

Example — installing the responsive-UI skill:

```bash
cp -r flutter-universal/skills/flutter-zero-overflow-ui .claude/skills/
```

## Compatibility

| Canonical frontmatter | Claude Code expectation | Status |
|---|---|---|
| `name: flutter-*` (lowercase, hyphens) | lowercase letters/numbers/hyphens | compatible |
| `description` (one long line) | recommended, ≤ ~1,024 characters | check length of your chosen skill |

## Safety contract preserved

Skills instruct the agent to audit first and to require explicit approval before edits. That behavior is part of the canonical skill text and therefore arrives with the copy. Do not edit the copied `SKILL.md` to remove approval gates — that would fork the standard.

## End-to-end verification procedure (not yet executed)

Status: **NOT VERIFIED** (no live Claude Code instance driven in this environment).

1. **Setup**: In a sample Flutter project (e.g., `examples/adaptive_form`), copy `skills/flutter-zero-overflow-ui` into `.claude/skills/flutter-zero-overflow-ui/`.
2. **Discovery check**: Start Claude Code in that project and ask: *"What Flutter Universal skills are available?"*
   - Expected: Claude Code lists `flutter-zero-overflow-ui` from `.claude/skills/`.
3. **Trigger & read-only audit check**: Ask: *"Audit this form for overflow and accessibility issues."*
   - Expected: The agent reads `SKILL.md`, inspects `lib/` and `test/`, and produces a read-only audit report **without** modifying files first.
4. **Approval gate check**: Verify the agent asks for explicit approval before editing any `.dart` files or running mutating commands.
5. **Pass criteria**: All 4 steps succeed without editing `SKILL.md` or bypassing approval gates; record the Claude Code version and date in `agents/README.md` before promoting `FU-AI-002`.

## Update / removal

- **Update**: re-copy the changed skill folders from this repository into
  `.claude/skills/` (overwrite). Skills are single-file; no other state exists.
- **Removal**: delete `.claude/skills/<skill-name>/`. Nothing else is created
  by this adapter — no hooks, no settings changes.
