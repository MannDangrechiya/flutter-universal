# Phase 22 — Ecosystem consolidation report

Date: 2026-12-13
Environment: Windows 11, Flutter 3.50.1 stable, Dart 3.14.0.
Verification semantics: **passed** = command executed here and succeeded;
**failed** = executed and failed; **not executed** = no run recorded.

## Scope

Four packages that existed as separate repositories and on pub.dev at `0.1.0`
were moved into `packages/` and upgraded to `0.2.0`:

| Package | Old source repo | In-repo path |
|---|---|---|
| `dart_core_toolkit` | `~/Documents/dart_core_toolkit` | `packages/dart_core_toolkit` |
| `dart_api_response_kit` | `~/Documents/Mann-PD/flutter_network_kit` | `packages/dart_api_response_kit` |
| `flutter_glass_ui` | `~/Documents/flutter_glass_ui` | `packages/flutter_glass_ui` |
| `flutter_book_viewer` | `~/Documents/flutter_book_viewer` | `packages/flutter_book_viewer` |

The old repositories are now stale copies of the single-file `0.1.0` API. Do not
edit them; publish from this repository.

## Defects found and fixed

All fixes were re-tested after the change.

1. `flutter_book_viewer/lib/src/page_indicator.dart` — `_PageIndicatorDot` was
   declared twice (compile error). The duplicate was deleted.
2. `flutter_book_viewer/lib/src/collage.dart` — `CollageSlot` had gained a
   `const` constructor with an assert that called a closure. The constructor now
   validates in its body and throws `ArgumentError` naming the violated bound,
   which is what the documented contract and tests expect.
3. `flutter_book_viewer/lib/src/book_flip_viewer.dart` — unused loop variable.
4. `flutter_book_viewer/lib/src/page_indicator.dart` — the dot key existed only
   when `onTap` was set, so dots could not be found or tracked without taps. The
   key is now always on the dot.
5. `flutter_glass_ui/lib/src/glass_button.dart` and `status_badge.dart` — an
   explicit `semanticsLabel` was merged with the visible text ("Save
   document\nSave"). `excludeSemantics: true` now makes screen readers read one
   clear label.
6. Tests updated for current framework APIs: `SemanticsFlag` import,
   `TestGesture.up()` / `moveTo()`, `tester.ensureSemantics()`, drag instead of
   high-velocity fling (a fling can skip pages), loose constraints for the
   `aspectRatio` case, and rect expectations compared against the grid origin.
7. `packages/flutter_universal_testing/CHANGELOG.md` — invalid UTF-8; rewritten
   as plain UTF-8 with ASCII dashes.
8. Changelogs for the four packages had no `0.2.0` section; added.

## Executed verification

| Gate | Command | Result |
|---|---|---|
| core-toolkit analyze | `dart analyze` | passed — no issues |
| core-toolkit tests | `dart test` | passed — 67/67 |
| api-kit analyze | `dart analyze` | passed — no issues |
| api-kit tests | `dart test` | passed — 58/58 |
| glass-ui analyze | `flutter analyze` | passed — no issues |
| glass-ui tests | `flutter test` | passed — 22/22 |
| book-viewer analyze | `flutter analyze` | passed — no issues |
| book-viewer tests | `flutter test` | passed — 25/25 |
| core format | `dart format --set-exit-if-changed` | passed |
| examples analyze | `dart analyze example`, `flutter analyze` in `example/` | passed — no issues |
| registry | `dart run tools/flutter_universal/bin/main.dart validate` | passed |

## Publish dry runs

`dart pub publish --dry-run` / `flutter pub publish --dry-run`:

| Package | Version | Result |
|---|---|---|
| `dart_core_toolkit` | 0.2.0 | 0 errors, 0 warnings (changelog warning fixed) |
| `dart_api_response_kit` | 0.2.0 | 0 errors, 0 warnings (changelog warning fixed) |
| `flutter_glass_ui` | 0.2.0 | 0 errors, 0 warnings (changelog warning fixed) |
| `flutter_book_viewer` | 0.2.0 | 0 errors, 0 warnings (changelog warning fixed) |
| `flutter_universal_core` | 1.0.0 | 0 errors, 0 warnings |
| `flutter_universal_testing` | 1.1.0 | 0 errors after the UTF-8 fix |

## Published (executed 2026-12-13)

Maintainer account `manndangrechiya6961@gmail.com`. `pub publish --force` was
run in each package directory and the server accepted every upload:

| Package | Version | Result |
|---|---|---|
| `dart_core_toolkit` | 0.2.0 | uploaded, live on pub.dev |
| `dart_api_response_kit` | 0.2.0 | uploaded, live on pub.dev |
| `flutter_glass_ui` | 0.2.0 | uploaded, live on pub.dev |
| `flutter_book_viewer` | 0.2.0 | uploaded, live on pub.dev |

Confirmed afterwards with `https://pub.dev/api/packages/<name>`: `latest` is
`0.2.0` for all four.

## Not executed

- `flutter_universal_testing` 1.1.0 publish (prepared, not uploaded).
- GitHub release notes. The commit and push are done separately from this report.
- iOS / macOS / Linux builds — no such hosts here.
- Real-device visual review of the glass effect and page flipping.

## Follow-ups

1. Publish `flutter_universal_testing` 1.1.0 (steps in
   `docs/PUBLISHING_CHECKLIST.md`).
2. Tag `v0.2.0` and add GitHub release notes.
3. Archive the four old standalone repositories. They are not on GitHub
   (`mann-pd/...` returns 404), so only the local folders needed the update;
   their pubspec metadata now points at this repository.
4. Add the package feature plan in `ROADMAP.md` to the registry as `PLANNED`
   capabilities before any of it is built.
