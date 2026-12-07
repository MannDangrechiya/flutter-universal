# FU-CORE-001 — Safe project discovery and change control

## Requirements

1. An audit MUST begin with project inventory and relevant source inspection.
2. An agent MUST identify uncertainty rather than inventing architecture, SDK versions, or platform support.
3. Audit-only workflows MUST NOT modify files.
4. Code edits, dependency changes, generated-file rewrites, Git commits/pushes, publishing, and deployment MUST require explicit user approval.
5. Changes SHOULD be minimal, scoped, and grouped by concern.
6. Verification reports MUST list exact commands and outcomes; skipped checks MUST be labeled skipped.
7. Existing user changes MUST be preserved.
8. Secrets MUST NOT be printed, committed, or copied into examples.

## Recommended audit report

- Project facts (observed)
- Unknowns and assumptions
- Findings with severity, file/line evidence, and impact
- Recommended changes
- Tests/checks run and results
- Remaining risks and unverified platforms
