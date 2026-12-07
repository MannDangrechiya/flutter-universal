# Implementation plan

## Workstream A — Foundation and governance
- Create the public repository under the confirmed owner.
- Add MIT license, default branch, issue templates, labels, and branch protections.
- Decide maintainers and security contact.
- Add a release checklist.

## Workstream B — Canonical standards
- Split standards by topic and assign stable IDs.
- Define requirement levels and exceptions.
- Add a traceability table: standard → skill → package/tool → test.
- Review Flutter/Dart recommendations against current SDK documentation before release.

## Workstream C — Skills
- Use one predictable skill format.
- Add discovery/audit workflow before implementation workflow.
- Add explicit approval gates for file edits, dependency changes, Git writes, and releases.
- Add validation examples and expected report format.

## Workstream D — Packages
- Start with the smallest proven reusable primitives.
- Keep dependencies minimal.
- Support only SDK/platform combinations actually tested.
- Provide API docs, examples, tests, and changelog.

## Workstream E — CLI
- Read-only project inventory first.
- Deterministic text and JSON reports.
- No network calls by default.
- No automatic code edits in the initial CLI.
- Later add opt-in fixes with preview and rollback guidance.

## Workstream F — Verification
- Unit tests for pure Dart logic.
- Widget tests for layout and semantics.
- Integration tests for key workflows.
- CI matrix for available operating systems and Flutter channels.
- Record unavailable platform tests rather than treating them as passed.

## Definition of done

A feature is done only when:
- scope and limitations are documented;
- implementation is reviewed;
- relevant tests pass;
- supported versions/platforms are stated;
- security/privacy implications are considered;
- examples and migration notes are updated.
