# Phase 23 — core 1.0.1 and testing 1.1.0 release report

Date: 2026-12-13
Environment: Windows 11, Flutter 3.50.1 stable, Dart 3.14.0.
Verification semantics: **passed** = the command ran here; **not executed** = no
run recorded.

## Why this release

pub.dev reported two problems with the 1.0.0 releases:

| Package | Problem at 1.0.0 | Points lost |
|---|---|---|
| `flutter_universal_core` | Analysis never completed (no log after 2 hours); description 213 characters; no `example/` | 20 (blocked) |
| `flutter_universal_testing` | Description 188 characters; no `example/` | 20 |

pub.dev wants a description between 60 and 180 characters, an `example/`
folder, and a `repository` URL whose location holds a `pubspec.yaml` with the
matching package name.

## Changes

- Descriptions shortened to 119 characters (core) and 128 (testing).
- `example/` added to both packages. The testing example is a sign-in form plus
  a test that runs it through all six matrix cases.
- `repository` now points at the package folder inside the monorepo, so pub.dev
  can verify it.
- `topics` added to both packages.
- `flutter_universal_core` version `1.0.1`; `flutter_universal_testing` version
  `1.1.0` (the new `a11y-320x568@2.0x` case was already staged at 1.1.0).
- README status table, roadmap ticks, and registry versions updated.

## Executed verification

| Gate | Result |
|---|---|
| `bash tools/verify_all.sh` | passed — 17/17 gates |
| `flutter_universal_core`: `dart analyze`, `dart test` | passed — no issues, 13/13 |
| `flutter_universal_core`: `dart run example/main.dart` | passed — printed the failure, evidence, and skipped records |
| `flutter_universal_testing`: `flutter analyze`, `flutter test` | passed — no issues, 12/12 |
| `flutter_universal_testing/example`: `flutter analyze`, `flutter test` | passed — no issues, 6/6 viewport cases |
| Registry `validate` | passed |
| Both `pub publish --dry-run` | 1 warning each (uncommitted files), no errors |

## Published (executed)

| Package | Version | Server response |
|---|---|---|
| `flutter_universal_core` | 1.0.1 | uploaded |
| `flutter_universal_testing` | 1.1.0 | uploaded |

Scores after analysis are recorded in the final chat report; re-check with
`https://pub.dev/api/packages/<name>/score`.

## Repository status at release time

- `main` was clean and equal to `origin/main` at `aa8f3d6`.
- CI: latest `ci` run on `main` — completed, conclusion `success`.
- Open pull requests: 2 Dependabot action bumps (checkout 4.4.0 to 7.0.1,
  setup-java 4.9.1 to 6.3.0). Both branch CI runs succeeded; neither is merged.
- Tags: `v1.0.0` only. No tag for the 0.2.1 toolkit releases.

## Not executed

- iOS, macOS, and Linux builds.
- Merging the two Dependabot pull requests.
- A GitHub release or tag for these package versions.
