# Skills

Canonical skills live here. Each skill should be portable Markdown and reference standards rather than duplicating them.

## Skill contract

Every skill MUST include:
1. Name and concise description.
2. Trigger conditions and exclusions.
3. Required project discovery.
4. Safe, incremental workflow.
5. Approval gates.
6. Expected output/report.
7. Verification commands and acceptance criteria.
8. Known limitations.

Skills should default to audit-first when the user has not authorized modifications.

## Catalog (10 skills)

| Skill | Layer | Standard(s) served |
|---|---|---|
| [flutter-discovery-audit](flutter-discovery-audit/SKILL.md) | core | FU-CORE-001 |
| [flutter-architecture-audit](flutter-architecture-audit/SKILL.md) | core | FU-ARCH-001/002 |
| [flutter-state-navigation](flutter-state-navigation/SKILL.md) | core | FU-STATE-001/002 |
| [flutter-networking-api](flutter-networking-api/SKILL.md) | core | FU-NET-001 |
| [flutter-testing-strategy](flutter-testing-strategy/SKILL.md) | core | FU-TEST-001 |
| [flutter-zero-overflow-ui](flutter-zero-overflow-ui/SKILL.md) | ui (baseline, preserved) | FU-UI-001, FU-A11Y-001 |
| [flutter-security-review](flutter-security-review/SKILL.md) | specialized | FU-SEC-001 |
| [flutter-performance-profiling](flutter-performance-profiling/SKILL.md) | specialized | FU-PERF-001 |
| [flutter-data-offline](flutter-data-offline/SKILL.md) | specialized | FU-DATA-001 |
| [flutter-platform-compatibility](flutter-platform-compatibility/SKILL.md) | specialized | FU-PLAT-001 |

Agent installation adapters live in [`agents/`](../agents/README.md).
