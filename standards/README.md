# Engineering standards

These documents define the project's canonical engineering expectations.

## Requirement levels

- **MUST:** required for conformance unless a documented exception applies.
- **SHOULD:** recommended; deviations require a reason.
- **MAY:** optional technique.

## Standards index

| ID | Standard | Status | Source |
|---|---|---|---|
| FU-CORE-001 | Safe project discovery and change control | Initial | core.md |
| FU-UI-001 | Responsive layout and overflow resilience | Initial | responsive-ui.md |
| FU-A11Y-001 | Accessibility and text scaling | Initial | accessibility.md |
| FU-TEST-001 | Verification and test evidence | Initial | testing.md |
| FU-PLAT-001 | Platform capability declarations | Initial | platforms.md |
| FU-SEC-001 | Secrets and security hygiene | Initial | security.md |
| FU-ARCH-001 | Architecture selection and domain boundaries | New | architecture.md |
| FU-ARCH-002 | Legacy migration and technical debt | New | architecture.md |
| FU-STATE-001 | State management (library-neutral) | New | state-and-navigation.md |
| FU-STATE-002 | Navigation and routing | New | state-and-navigation.md |
| FU-NET-001 | Backend and networking | New | backend-and-networking.md |
| FU-DATA-001 | Data, persistence and offline-first | New | data-and-offline.md |
| FU-PERF-001 | Performance engineering | New | performance.md |
| FU-UI-101 | Design systems, themes and component architecture | New | ui.md |
| FU-UI-102 | States, feedback and interaction patterns | New | ui.md |

Statuses ("Initial" = pre-expansion baseline, "New" = added by the platform-expansion effort) are informational; the authoritative status of related capabilities lives in `registry/capabilities.yaml`.

Standards are living guidance. Validate SDK-specific details against current Flutter/Dart documentation before treating them as release-tested.
