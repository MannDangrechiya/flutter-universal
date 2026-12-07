# FU-TEST-001 — Verification and test evidence

## Test layers

- Unit tests: pure logic and transformations.
- Widget tests: layout, interaction, semantics, and representative constraints.
- Integration tests: critical user journeys and platform integrations.
- Golden tests: visual regression for intentionally stable surfaces.
- Manual/device checks: behavior that widget tests cannot faithfully simulate.

## Rules

- Tests SHOULD be deterministic and independent.
- Avoid relying on arbitrary delays; use controlled fakes and synchronization.
- Test loading, success, empty, error, and offline states where relevant.
- Responsive tests MUST check captured Flutter exceptions and overflow diagnostics.
- A passing test suite MUST NOT be described as proving all devices are supported.
- Record command, SDK version, platform, and result in release evidence.
