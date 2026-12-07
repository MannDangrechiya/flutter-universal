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

## Untested here

No Claude Code session was driven by this repository's build process, so automatic discovery in a real Claude Code install is **not yet verified**. Report issues rather than silently modifying the adapters.
