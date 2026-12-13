# Codex adapter

Installs Flutter Universal routing into OpenAI Codex via `AGENTS.md`. Format verified against the official Codex `AGENTS.md` documentation (root-down merge, one file per directory), checked 2026-12; see [agents/README.md](../README.md).

## Install

1. Make this repository available inside (or beside) your project, e.g. as `flutter-universal/`.
2. Copy `agents/codex/AGENTS.md` to your project root as `AGENTS.md` (or merge its routing section into your existing `AGENTS.md`).
3. Update the `skills/...` paths in `AGENTS.md` if your checkout lives under a subdirectory (e.g. `flutter-universal/skills/...`).

## End-to-end verification procedure (not yet executed)

Status: **NOT VERIFIED** (no live Codex instance driven in this environment).

1. **Setup**: In a sample Flutter project, place `AGENTS.md` at the repo root and ensure `skills/` is accessible at the configured path.
2. **Instruction loading check**: Start a Codex session and ask: *"Which Flutter Universal skills apply to auditing a Flutter project?"*
   - Expected: Codex cites `flutter-discovery-audit` and the routing table from `AGENTS.md`.
3. **Skill execution & read-only check**: Ask: *"Run a discovery audit on this project."*
   - Expected: Codex opens `skills/flutter-discovery-audit/SKILL.md`, inspects `pubspec.yaml`/tests read-only, and outputs findings without modifying files.
4. **Approval gate check**: Verify Codex asks for explicit approval before making code or dependency edits.
5. **Pass criteria**: All 4 steps succeed in a live Codex session; record the Codex CLI/app version and date in `agents/README.md` before promoting `FU-AI-002`.

## Update / removal

- **Update**: re-copy `agents/codex/AGENTS.md` to your project root and re-apply
  your path adjustments (step 3 of Install). If you merged the routing section
  into an existing `AGENTS.md`, re-merge manually.
- **Removal**: delete the routing section from your project's `AGENTS.md`
  (or the file itself if this adapter is its only content). The referenced
  `flutter-universal/` checkout is a plain folder and can be deleted freely.
