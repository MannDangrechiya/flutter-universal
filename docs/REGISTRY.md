# Capability registry

`registry/capabilities.yaml` is the single source of truth for what Flutter Universal claims to offer. Every roadmap item maps to one or more capability IDs. Documentation alone never promotes a capability out of `PLANNED`.

## Statuses and promotion gates

| Status | Meaning | Promotion requires |
|---|---|---|
| `PLANNED` | Designed, not yet built | `criteria` met and evidence recorded |
| `EXPERIMENTAL` | Exists; may change arbitrarily; usage warned | Reviewed implementation + at least one executed verification run |
| `BETA` | Usable; API/behavior may still change | Sustained verification, documented limitations, no known correctness gaps |
| `STABLE` | SemVer-committed API; production-tolerated | Executed tests across declared platforms + release review recorded |
| `DEPRECATED` | Scheduled for removal | Migration path documented |

## Verification result semantics

All verification reports in this repository distinguish exactly four states:

- **passed** — the command was executed in this environment and succeeded;
- **failed** — the command was executed and failed (raw error quoted);
- **skipped** — the command was deliberately not run;
- **not applicable** — the check does not apply to the artifact.

"Passed" is never claimed for a command that was not executed. Platform behaviors that could not be executed locally (e.g. iOS builds on a Windows host) are marked `documented-only(platform)` in the registry.

## Dependency rule

A capability may only depend on capabilities that are at `EXPERIMENTAL` or above, or explicitly declared as `PLANNED` prerequisites in the build order. Cycles are forbidden.

## Roadmap mapping

| Roadmap milestone | Capability IDs |
|---|---|
| 0.1.0 Foundation | FU-UI-001, FU-A11Y-001, FU-TEST-001, FU-SEC-001, FU-PLAT-001, FU-UI-002 |
| 0.2.0 Core skills | FU-ARCH-002, FU-AI-003, FU-STATE-001/002, FU-NET-002, FU-TEST-002, FU-AI-002 |
| 0.3.0 Packages | FU-PKG-001, FU-PKG-002, FU-PKG-003 (gated) |
| 0.4.0 CLI | FU-CLI-001 |
| 0.5.0 CI/verification | FU-DEVOPS-001, FU-SEC-002 |
| 0.6.0 Platforms | FU-PLAT-101…105, FU-INT-101 |
| Ongoing | FU-ARCH-001, FU-UI-101/102, FU-A11Y-002, FU-DATA-001, FU-PERF-001/002, FU-DEVOPS-002, FU-INT-001 |

Standards IDs `FU-CORE-001`, `FU-SEC-001`, etc. remain as authored in `standards/`; this registry catalogs capabilities, and standard documents are themselves evidence for several capabilities (e.g. FU-UI-001).
