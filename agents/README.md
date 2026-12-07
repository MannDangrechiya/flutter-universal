# Agent adapters

Adapters install the canonical skills (`skills/**/SKILL.md`) into specific agents. They deliberately contain **no engineering rules** — skills and standards remain the single source of truth, per docs/AGENT_COMPATIBILITY.md.

## Verification status (honest)

| Adapter | Format verified against | Installation method verified by execution |
|---|---|---|
| `claude/` | code.claude.com/docs/en/skills (2026-12): project skills at `.claude/skills/<name>/SKILL.md`, personal at `~/.claude/skills/`; frontmatter fields `name` (lowercase/hyphens) and `description` recommended, unknown fields ignored | **No** — no Claude Code instance was driven in this environment |
| `codex/` | Codex docs (Custom instructions with AGENTS.md): `AGENTS.md` at project root, root-down merge, one file per directory | **No** |
| `cursor/` | Cursor rules docs: `.cursor/rules/*.mdc` recognized; plain `.md` ignored (needs frontmatter `description`/`globs`/`alwaysApply`) | **No** |

Every adapter therefore ships as **EXPERIMENTAL** in the registry (FU-AI-002): formats match current official documentation, but no actual agent installation has been executed by the maintainers. Do not claim more than that table says.

## Canonical-skill compatibility notes

- Claude Code skills expect `name` to contain only lowercase letters, numbers, hyphens — all canonical skill names already comply (`flutter-zero-overflow-ui`, `flutter-discovery-audit`, …).
- Claude Code and Cursor load *single files*; canonical skills never reference sidecar files, so copying one folder installs completely.
- Codex has no skill mechanism: the adapter's AGENTS.md teaches Codex to open the canonical `SKILL.md` when a trigger matches. File paths in AGENTS.md point into the consumer's project copy of this repository or a submodule.
