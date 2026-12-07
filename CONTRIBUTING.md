# Contributing

Thanks for helping improve Flutter Universal.

## Before opening an issue or pull request

- Search existing issues and pull requests.
- Explain the affected Flutter/Dart versions and target platforms.
- Include a minimal reproduction for bugs where possible.
- Never include secrets, signing keys, personal data, or production credentials.

## Contribution rules

- Keep canonical engineering guidance in `standards/`.
- Keep agent instructions in `skills/`; link to standards instead of duplicating them.
- Keep reusable code in `packages/` and command-line workflows in `tools/`.
- Document platform limitations and tested versions.
- Prefer small, independently reviewable pull requests.
- Do not claim a check passed unless its command was actually run and its result recorded.
- Do not weaken tests or security controls merely to make CI pass.

## Pull request checklist

- [ ] Scope and motivation are clear.
- [ ] Relevant documentation is updated.
- [ ] Tests are added or updated.
- [ ] Formatting and static analysis pass (when applicable).
- [ ] Platform and SDK compatibility is documented.
- [ ] Breaking changes and migration steps are documented.
- [ ] No secrets or unrelated generated files are included.

## Development status

The repository is currently in its foundation milestone. Package APIs and CLI commands are not stable yet. Discuss substantial API proposals before implementing them.
