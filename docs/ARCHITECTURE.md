# Architecture

## Product model

Flutter Universal has four cooperating layers:

```text
AI agent adapters
       |
Canonical skills (workflow instructions)
       |
Standards + reference guidance
       |
Packages / CLI / templates / CI (executable implementation and verification)
```

The standards are the source of truth. Skills explain how an agent applies those standards. Packages provide optional reusable code. The CLI discovers and audits a host project. CI verifies repeatable checks.

## Repository boundaries

### `standards/`
Normative rules. Each standard must state:
- requirement level: MUST, SHOULD, MAY;
- rationale and applicability;
- exceptions and platform caveats;
- verification method;
- links to related skills and tests.

### `skills/`
Agent-readable procedures. A skill must:
- inspect before editing;
- identify relevant project conventions;
- explain when it applies and when it does not;
- ask for approval before risky or broad changes;
- run relevant checks and report exact evidence;
- distinguish findings from fixes.

### `packages/`
Optional Dart/Flutter libraries. Avoid creating abstractions without a demonstrated reusable use case. Packages must not force a state-management or routing choice.

### `tools/`
Developer tooling, including the future CLI. Audit commands are read-only by default. Fix commands require explicit opt-in and produce a preview/diff where practical.

### `templates/`
Copyable starter configurations, tests, and workflows. Templates must be labeled with the versions they were tested against.

### `examples/`
Small reference projects demonstrating patterns. Examples are illustrative, not mandatory architecture.

## Host-project discovery contract

Before an audit or change, determine what can be established:
- Flutter and Dart SDK constraints;
- package manager and lockfile;
- target platforms and platform folders;
- app entry points and routing;
- state management and dependency injection;
- architecture and feature boundaries;
- analysis options and lint configuration;
- test structure and current test status;
- CI/release configuration;
- existing local modifications, if Git metadata is available.

Do not assume missing information. Mark unknowns as unknown.

## Safe execution model

1. Inventory.
2. Read relevant files.
3. Produce findings with severity and evidence.
4. Propose a minimal change plan.
5. Obtain approval for modifications.
6. Apply changes in bounded batches.
7. Run targeted checks, then broader checks.
8. Summarize changed files, commands, results, and remaining risks.

Never run destructive Git operations, publish, deploy, rotate credentials, or change production services without explicit authorization.

## Compatibility strategy

The project is framework-agnostic at the instruction layer and Flutter/Dart-specific at the implementation layer. Platform support is capability-based: a package or feature must declare which platforms it supports and why.

## Versioning

- Standards use semantic versioning at the collection level.
- Package APIs follow SemVer once declared stable.
- CLI output schemas are versioned.
- Breaking changes require migration notes.
- Agent adapters must declare the canonical skill revision they target.
