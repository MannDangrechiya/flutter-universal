# flutter_universal_testing

[![pub.dev](https://img.shields.io/pub/v/flutter_universal_testing.svg)](https://pub.dev/packages/flutter_universal_testing)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Widget-test harnesses implementing the responsive verification matrix from standard FU-UI-001: your UI runs against every documented viewport case (compact phone, phone with keyboard, tablet, landscape, high text scaling), and any layout exception fails the test **with the case's name attached**.

## Usage

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_universal_testing/flutter_universal_testing.dart';

for (final c in ViewportCase.fuResponsiveMatrix) {
  testWidgets('login form adapts to ${c.name}', (tester) async {
    await pumpViewportCase(tester, c, (context) => const LoginForm());
    // optional: verify the primary action is reachable & tappable, not just overflow-free
    await expectActionReachable(tester, find.text('Sign in'));
  });
}
```

A failing case reads:

```
viewport case compact-320x568@1.5x raised an exception:
A RenderFlex overflowed by 80 pixels on the right. (+1 more)
```

## What it does

- Configures the test surface: logical size × device pixel ratio (per `ViewportCase`).
- Injects a `MediaQuery` below `MaterialApp` so text scaling (`TextScaler.linear`), keyboard `viewInsets`, and safe-area `padding` reach the widget tree exactly as configured.
- Provides Material localizations so Material widgets build in tests.
- Drains all layout exceptions via the framework's supported `takeException` channel and attributes them to the case; nothing is swallowed, nothing is pre-failed.
- Includes `expectActionReachable(tester, finder)` to verify a primary CTA is still scrolled into view, hit-testable, and tappable at small viewports and high text scales (e.g. `393×852@1.8x`, `320×568@2.0x`) — catching usability regressions even when no overflow error is thrown.

## What it cannot do (honest limitations)

- Simulates, does not reproduce, real OS text shaping, real keyboard metrics, or device-specific safe areas. Real-device/manual checks remain part of the FU-UI-001 matrix.
- The bundled matrix (`ViewportCase.fuResponsiveMatrix`) is the **minimum**; projects should extend it (e.g., RTL locales, their real keyboard inset values).
- An infinite-animation surface needs `settle: false` because the harness calls `pumpAndSettle` by default.

## The bundled matrix

| Case | Size (logical) | Notes |
|---|---|---|
| `compact-320x568@1.5x` | 320×568 | small phone, 1.5× text |
| `phone-393x852-keyboard` | 393×852 | 291 px keyboard inset |
| `tablet-800x1280` | 800×1280 | dpr 2.0 |
| `landscape-1280x800` | 1280×800 | dpr 2.0 landscape |
| `a11y-393x852@1.8x` | 393×852 | 1.8× accessibility scale |
| `a11y-320x568@2.0x` | 320×568 | smallest screen at 2× text |

## Example

[`example/`](example/) holds a small sign-in form and a test that runs it
through every case:

```dart
for (final c in ViewportCase.fuResponsiveMatrix) {
  testWidgets('SignInCard fits ${c.name}', (tester) async {
    await pumpViewportCase(tester, c, (_) => const SignInCard());
    await expectActionReachable(tester, find.text('Sign in'));
  });
}
```

Run it with `cd example && flutter test`.

## Requirements

- Flutter 3.24 or newer.
- Dart SDK 3.6 or newer.
- Dependencies: `flutter` and `flutter_test` from the SDK only.

## Platforms

Tests run wherever `flutter test` runs: Android, iOS, Windows, macOS, and
Linux. The harness itself is a test-time tool; it ships no app code.

## Related packages

- [`flutter_universal_core`](https://pub.dev/packages/flutter_universal_core) —
  the `Evidence` records these tests feed.
- [`flutter_glass_ui`](https://pub.dev/packages/flutter_glass_ui) and
  [`flutter_book_viewer`](https://pub.dev/packages/flutter_book_viewer) —
  widget packages that can be checked with this harness.

## Compatibility

- Flutter dart SDK `>=3.6.0 <4.0.0`; tested against Flutter 3.47.2 stable / Dart 3.13.2.
- Runs wherever `flutter test` runs. No plugin platforms; no assets.
- Dependencies: `flutter` and `flutter_test` from the SDK.

## Verification

```bash
cd packages/flutter_universal_testing
flutter analyze
flutter test
```

## Installation

```yaml
dev_dependencies:
  flutter_universal_testing: ^1.2.0
```

Published on pub.dev: https://pub.dev/packages/flutter_universal_testing

Or as a path dependency from a local clone:

```yaml
dev_dependencies:
  flutter_universal_testing:
    path: ../flutter-universal/packages/flutter_universal_testing
```

## Issues and contributions

Report a bug or request a feature in the
[issue tracker](https://github.com/MannDangrechiya/flutter-universal/issues).
Read
[CONTRIBUTING.md](https://github.com/MannDangrechiya/flutter-universal/blob/main/CONTRIBUTING.md)
before you open a pull request.

## License

MIT — see [LICENSE](LICENSE) and [CHANGELOG](CHANGELOG.md).

## FAQ & Troubleshooting

- **Why must `flutter_universal_testing` be in `dev_dependencies`?** It imports `flutter_test` from the Flutter SDK, which is only available in test builds.
- **How do I test RTL layouts?** Pass `textDirection: TextDirection.rtl` to `ViewportCase`.
