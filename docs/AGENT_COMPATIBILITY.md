# AI-agent compatibility

## Canonical source

`skills/**/SKILL.md` is the canonical source for workflows. Keep engineering requirements in `standards/` and reference them from skills.

## Adapter strategy

Provide thin adapters for:
- Claude Code
- OpenAI Codex
- Cursor
- Other agents that can consume Markdown instructions

Adapters should:
- point to canonical skill files;
- preserve safety and approval requirements;
- avoid copying large standards verbatim;
- declare tested agent versions or dates when known;
- degrade gracefully when an agent does not support a feature.

## No compatibility overclaims

A Markdown skill may be readable by many agents, but automatic discovery, tool invocation, frontmatter parsing, and nested-file loading differ. State which installation method has actually been tested for each agent.

## Planned layout

```text
agents/
  claude/
  codex/
  cursor/
```

Agent-specific files will be added only after the corresponding formats and discovery rules are verified against current official documentation.
