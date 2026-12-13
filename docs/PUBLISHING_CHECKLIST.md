# Package Publishing Checklist

Used before publishing any package in `packages/` to pub.dev. **Publishing
requires explicit maintainer authorization** — this checklist does not
authorize a publish by itself.

## Pre-flight (all must be green)

- [x] `cd packages/flutter_universal_core && dart format --set-exit-if-changed . && dart analyze && dart test`
- [x] `cd packages/flutter_universal_testing && flutter analyze && flutter test`
- [x] `cd examples/adaptive_form && flutter analyze && flutter test`
- [x] `cd tools/flutter_universal && dart run bin/main.dart validate --skills-root ../../skills`
- [x] `flutter build web` and `flutter build apk --debug` of a consuming app (or the CI build jobs on the release commit)
- [x] `cd packages/dart_core_toolkit && dart analyze && dart test` (67/67)
- [x] `cd packages/dart_api_response_kit && dart analyze && dart test` (58/58)
- [x] `cd packages/flutter_glass_ui && flutter analyze && flutter test` (22/22)
- [x] `cd packages/flutter_book_viewer && flutter analyze && flutter test` (25/25)

**Note:** `flutter analyze` must exit 0, not just show no errors. These four
packages set `// ignore_for_file: deprecated_member_use` on files that import
`package:flutter/material.dart`, because Flutter 3.47+ deprecates it in favour of
`material_ui`. Migrate only when the package's declared Flutter floor allows it.

## Metadata

- [x] `version:` bumped per SemVer (release type agreed)
- [x] `CHANGELOG.md` entry dated and accurate (no "Unreleased" left)
- [x] `repository` / `issue_tracker` / `homepage` point at the real GitHub URLs
- [x] `topics:` set (5 max per package)
- [x] `LICENSE` present inside the package directory
- [x] `example/` present so the pub.dev example tab has content
- [x] No placeholder URLs, no secrets, no personal data in the package

## Dry run

- [x] `dart pub publish --dry-run` / `flutter pub publish --dry-run` exits 0 for
      each of the six packages
- [x] Every warning fixed — the only warning left was the missing `0.2.0`
      CHANGELOG entry, now added
- [x] `example/` analyzed with no issues

## Publish (authorized step)

**Done for 0.2.1 on 2026-12-13** — all four toolkit packages were published by
the maintainer account. Keep the commands below for the next release.

**Also released:** `flutter_universal_core` 1.0.1 and `flutter_universal_testing`
1.1.0 (shorter descriptions, `example/` folders, and subfolder repository URLs
so pub.dev can verify each package). Publish them with `dart pub publish` /
`flutter pub publish` from their package folders.

Publish in this order, from each package directory:

```bash
cd packages/dart_core_toolkit      && dart pub publish
cd ../dart_api_response_kit        && dart pub publish
cd ../flutter_glass_ui             && flutter pub publish
cd ../flutter_book_viewer          && flutter pub publish
cd ../flutter_universal_testing    && flutter pub publish   # 1.1.0
```

Then verify each pub.dev page (description, version, score) and update the
`install:` fields in `registry/capabilities.yaml` from "lives in-repo" to the
pub.dev package URL.

## Release tag (authorized step)

```bash
git add -A && git commit -m "release: ecosystem packages 0.2.0"
git tag -a v0.2.0 -m "Ecosystem packages 0.2.0"
git push origin main --follow-tags
```

## Never

- Never publish from CI without a human-authorized release process.
- Never publish with known failing gates or undocumented breaking changes.
- Never publish from the old standalone repositories — they are stale.
