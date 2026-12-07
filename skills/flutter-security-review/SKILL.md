---
name: flutter-security-review
description: Audit a Flutter project for security and privacy risks per FU-SEC-001 — secrets exposure, token/session handling, storage hygiene, TLS/validation, permission overreach, client-vs-server trust boundaries. Produces findings and a release-gate checklist result; never weakens security to pass checks.
---

# Flutter Security Review

## Mission

Find client-side security and privacy weaknesses with file:line evidence, and separate them clearly from server-side concerns that Flutter code cannot fix. Client findings are actionable; missing server enforcement is reported as a deployment dependency, never "solved" locally.

## Before editing

Run project discovery (or `flutter-universal audit` if available). Collect: dependencies with auth/storage/network roles, manifests/entitlements, storage call sites, logging statements, build/release configuration. This is an audit; nothing is edited.

## Triggers

- Pre-release review; auth/storage changes; new permissions; dependency-audit requests.

Excluded when: infrastructure/penetration testing of server systems is requested.

## Workflow

1. **Secrets**: search the repo for embedded keys/tokens (` apiKey`, ` secret`, `password =`), committed keystore/certificate files, `.env` artifacts (respecting `.gitignore` hygiene). Report location + exposure channel, not the secret value.
2. **Storage**: personal data/credentials in plain SharedPreferences/Hive/SQLite → map to secure-storage or server-side retention decisions.
3. **Transport**: TLS validation disabled (`badCertificateCallback` returning true), cleartext config grants, debug-only bypasses leaking into release.
4. **Auth boundary**: UI-gated features without server enforcement ("hiding controls is not authorization").
5. **Permissions**: each requested platform permission maps to a product justification; request-on-use vs at-startup posture noted.
6. **Dependencies**: list versions of security-relevant packages; flag abandoned/known-vulnerable ones for `flutter pub outdated` / `dart pub audit`-style follow-up.
7. Output the release-security checklist: each item passed / failed / skipped / not-applicable, with evidence per item.

## Approval gates

Audit-only by default. Any proposed fix (moving secrets to env config, rotating advice, storage migration) is a separate, explicitly approved edit plan. Never print secret values into the report; mask them.

## Deliverable

Findings with severity + file:line; trust-boundary inventory (client vs server); permission map; dependency security notes; completed release checklist with four-state results; explicit statement of what could not be checked.

## Verification and acceptance criteria

- Every finding quotes its own evidence location; no findings are inferred from naming alone without opening the file.
- Scanner-style greps and their exact commands are listed so results are reproducible.
- The report contains at least one "could not verify on this host" item (there always are some).

## Known limitations

- Cannot validate server-side controls. Cannot execute store scans without network in offline runs. Obfuscated/minified release binaries are not analyzed.
