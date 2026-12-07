# Roadmap

This roadmap is directional, not a promise of delivery dates. Each milestone must have acceptance criteria and evidence before being marked complete.

## 0.1.0 — Foundation (current)

- [x] Define scope, license, and agent-neutral principles.
- [x] Establish repository layout.
- [x] Document architecture and contribution expectations.
- [x] Define initial engineering standards.
- [x] Add the first responsive UI skill specification.
- [ ] Create the public GitHub repository and configure branch protections.
- [ ] Add maintainers, issue labels, and release process.

**Exit criteria:** repository structure is reviewed, docs are internally consistent, and project ownership/repository settings are configured.

## 0.2.0 — Core skills

- Architecture discovery and audit
- Responsive UI and accessibility
- State management and navigation
- API/networking and error handling
- Testing strategy and code quality
- Agent adapters that reference canonical skills

**Exit criteria:** each skill has scope, prerequisites, safe workflow, output contract, verification steps, and known limitations.

## 0.3.0 — Reusable packages

- `flutter_universal_core`: shared diagnostics/contracts only where a stable API is justified
- `flutter_universal_layout`: adaptive layout primitives and helpers
- `flutter_universal_test`: test utilities and viewport harnesses

**Exit criteria:** packages have documented APIs, tests, supported SDK ranges, examples, and pub.dev readiness review. Package names are provisional.

## 0.4.0 — CLI and project audit

- Project inventory and SDK detection
- Read-only audit report
- Skill recommendation based on detected project characteristics
- Explicitly approved fix planning
- Machine-readable JSON report

**Exit criteria:** CLI defaults to read-only, has tests, handles unknown project configurations safely, and never silently edits files.

## 0.5.0 — Verification and CI

- Formatting and analyzer checks
- Unit/widget/integration test templates
- Responsive viewport matrix
- Dependency and secret scanning
- GitHub Actions reusable workflows

**Exit criteria:** checks run on supported CI runners and report platform coverage accurately.

## 0.6.0 — Platform engineering

- Android and iOS build/release guidance
- Web and desktop compatibility matrix
- Permissions and native integration guidance
- App signing and release safety
- Store submission checklists

**Exit criteria:** platform-specific instructions are validated on actual supported toolchains; unsupported capabilities are clearly called out.

## 1.0.0 — Stable platform

- Stable package APIs and CLI contracts
- Versioned standards and migration policy
- Compatibility matrix
- Complete documentation and examples
- Security and release review
- Reproducible release artifacts

## Ongoing

- Localization and RTL
- Offline-first architecture
- Firebase integrations
- Payments and commerce patterns
- Background work and notifications
- Image/video performance
- Analytics and crash reporting
- Enterprise modularization

## Platform expansion (registry-tracked)

All expansion work is tracked in `registry/capabilities.yaml` (see `docs/REGISTRY.md` for status semantics). The phase order is defined in `docs/audits/phase-0-preservation-report.md` §8 entry checklist and the expansion brief: preservation audit → registry → standards → skills → packages → CLI → CI → adapters → examples → validation → docs → release readiness. Status changes in the registry are the completion record for this roadmap; planned items must not be marked done here without a registry status promotion.
