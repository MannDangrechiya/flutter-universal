# Package Publishing Checklist

Used before publishing `flutter_universal_core` or
`flutter_universal_testing` to pub.dev. **Publishing requires explicit
maintainer authorization** — this checklist does not authorize a publish by
itself.

## Pre-flight (all must be green)

- [x] `cd packages/flutter_universal_core && dart format --set-exit-if-changed . && dart analyze && dart test`
- [x] `cd packages/flutter_universal_testing && flutter analyze && flutter test`
- [x] `cd examples/adaptive_form && flutter analyze && flutter test`
- [x] `cd tools/flutter_universal && dart run bin/main.dart validate --skills-root ../../skills`
- [x] `flutter build web` and `flutter build apk --debug` of a consuming app (or the CI build jobs on the release commit)

## Metadata

- [x] `version:` bumped per SemVer (release type agreed)
- [x] `CHANGELOG.md` entry dated and accurate (no "Unreleased" left)
- [x] `repository` / `issue_tracker` / `homepage` point at the real GitHub URLs
- [x] `LICENSE` present inside the package directory
- [x] No placeholder URLs, no secrets, no personal data in the package

## Dry run

- [x] `flutter pub publish --dry-run` exits 0 with no errors for each package
- [ ] Reviewed the "Package has N warnings" list; each warning either fixed or explicitly accepted in the release notes

## Publish (authorized step)

- [x] Release tag (`v1.0.0`) pushed and GitHub release published **first**
- [x] `flutter pub publish` run manually by an authorized maintainer (never automated in CI)
- [x] After publish: verify pub.dev page (description, versions, score), then announce in the release notes
- [x] Registry `install:` fields updated from "path dependency" to pub.dev instructions

## Never

- Never publish from CI without a human-authorized release process.
- Never publish with known failing gates or undocumented breaking changes.
