# AGENTS.md — Flutter Universal routing

<!-- Flutter Universal adapter for OpenAI Codex. Format verified against the
     official Codex AGENTS.md docs (2026-12): root-down merge, one file per
     directory, no special frontmatter. -->

Copy this file into the **root** of the Dart/Flutter project where Codex works
(or place this repository as a subfolder and adjust the paths below). Codex
reads `AGENTS.md` at the project root and merges per-directory files with
closeness-wins precedence; keep instructions here minimal and point to the
canonical skill files instead of duplicating them.

## Routing rules

When the user's request matches a trigger below, FIRST read the referenced
skill file in full, then follow it exactly. If the file is missing, say so
and continue with your own judgment, stating what could not be verified.

| Request matches | Read |
|---|---|
| Auditing/reviewing a project for the first time | skills/flutter-discovery-audit/SKILL.md |
| Restructuring, module boundaries, legacy migration | skills/flutter-architecture-audit/SKILL.md |
| State lifecycle bugs, routing/deep-link issues | skills/flutter-state-navigation/SKILL.md |
| API/network layer work, error contracts, auth flows | skills/flutter-networking-api/SKILL.md |
| Test plans, flaky tests, missing regression coverage | skills/flutter-testing-strategy/SKILL.md |
| Security/privacy review, permission or secrets questions | skills/flutter-security-review/SKILL.md |
| Performance work (startup, jank, memory, size) | skills/flutter-performance-profiling/SKILL.md |
| Persistence, migrations, offline sync | skills/flutter-data-offline/SKILL.md |
| Platform support questions (Android/iOS/web/desktop) | skills/flutter-platform-compatibility/SKILL.md |
| Responsive layout/overflow work | skills/flutter-zero-overflow-ui/SKILL.md |

## Non-negotiable rules (apply even without a routed skill)

1. Inspect before edits; state what is unknown instead of guessing.
2. Audit-only unless the user authorized changes; edits need explicit approval
   per batch.
3. Never claim a check passed unless it was executed; label skipped checks.
4. Never weaken tests or security controls to make results pass.
5. Never commit or print secrets.
