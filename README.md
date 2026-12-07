# Flutter Universal

**An open-source Flutter engineering platform for AI-assisted development and production-quality applications.**

Flutter Universal combines portable AI-agent skills, reusable Flutter packages, a developer CLI, engineering standards, automated verification, and CI templates.

> Status: Foundation scaffold (`0.1.0`) — architecture and standards are being established. This is not yet a production-ready framework or a guarantee that every project is overflow-free, secure, or performant.

## Goals

- Work with existing and new Flutter projects without assuming a particular architecture.
- Keep engineering standards independent of any one AI coding agent.
- Provide optional, composable Flutter packages and CLI workflows.
- Turn important standards into repeatable tests and CI checks.
- Support Android, iOS, web, Windows, macOS, and Linux where the underlying Flutter feature and dependencies support them.

## Repository map

```text
.
├── .github/                 # issue templates and CI workflows
├── docs/                    # architecture, compatibility, release policy
├── packages/                # reusable Dart/Flutter packages
├── skills/                  # portable AI engineering skills
├── standards/               # normative engineering standards
├── templates/               # project and test templates
├── tools/                   # CLI and audit tooling
├── examples/                # reference application patterns
├── CONTRIBUTING.md
├── LICENSE
├── ROADMAP.md
└── SECURITY.md
```

## Quick start

The initial release is documentation-first. Start with:

1. [Architecture](docs/ARCHITECTURE.md)
2. [Core standards](standards/README.md)
3. [Roadmap](ROADMAP.md)
4. [Skill authoring guide](skills/README.md)
5. [Contribution guide](CONTRIBUTING.md)

No global installation is required for this foundation milestone.

## Design principles

1. **Inspect before changing:** understand the host project's SDK, architecture, conventions, tests, and constraints first.
2. **Opt in to mutations:** audit-only by default; require explicit approval for code changes, dependency upgrades, destructive operations, commits, pushes, and releases.
3. **Evidence over claims:** report commands, test coverage, platform coverage, and known gaps.
4. **Composable:** adopt one skill, package, template, or workflow without adopting the whole platform.
5. **Compatibility is explicit:** declare tested Flutter/Dart versions, platforms, and dependencies.
6. **No false universality:** distinguish universal guidance from project- or platform-specific implementation.
7. **Accessibility is functional:** support text scaling, semantics, keyboard navigation where relevant, contrast, and localization.

## AI-agent compatibility

The canonical skills are plain Markdown with structured metadata. Agent-specific adapters may be added for Claude Code, Codex, Cursor, and other tools. Adapters must point to the canonical skill rather than silently forking its engineering rules.

See [Agent compatibility](docs/AGENT_COMPATIBILITY.md).

## License

MIT. See [LICENSE](LICENSE).
