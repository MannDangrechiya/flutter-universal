# Migration Guide

## Migrating to Flutter Universal 1.0.0 (from 0.x)

This is Flutter Universal's first stable release. The public API surfaces of
`flutter_universal_core` and `flutter_universal_testing` are **unchanged**
from the 0.1.0/0.2.0 development snapshots — no code changes are required for
existing consumers.

### What changed

| Area | 0.x | 1.0.0 |
|---|---|---|
| Package versions | `0.1.0` (Unreleased) | `1.0.0` (SemVer-committed) |
| API surface | Could change arbitrarily | Breaking changes now require a major version bump |
| Registry statuses | All packages EXPERIMENTAL; FU-UI-001 BETA | `FU-PKG-001`, `FU-PKG-002`, `FU-UI-001` are STABLE (with recorded limitations) |
| Metadata | Path-dependency usage, placeholder URLs | In-package LICENSE files; real repository/issue-tracker metadata |

### Action required

- **Path-dependency consumers:** update your dependency constraint from
  `any`/`0.1.0` to `^1.0.0` in `pubspec.yaml`. No source changes needed.
- **Agent adapters:** unchanged and still EXPERIMENTAL (see
  `docs/AGENT_COMPATIBILITY.md` and `agents/README.md`).
- **Known limitations** carry over unchanged — see the compatibility matrix in
  the root README and `docs/audits/phase-18-cross-platform-verification-report.md`.

### Scope of the 1.0.0 stability claim

Stable: `flutter_universal_core` (Evidence/Failure/AuditReport primitives),
`flutter_universal_testing` (viewport matrix harness), the FU-UI-001 standard,
and the read-only CLI. Not stable (and not claimed stable): agent adapters
(EXPERIMENTAL), 5 BETA standards, and all PLANNED capabilities — see
`registry/capabilities.yaml`.
