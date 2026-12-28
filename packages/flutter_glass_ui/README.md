# flutter_glass_ui

[![pub.dev](https://img.shields.io/pub/v/flutter_glass_ui.svg)](https://pub.dev/packages/flutter_glass_ui)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Frosted-glass Flutter components that stay readable: glass buttons and cards,
responsive breakpoints, press feedback, and overflow-safe status badges with
screen-reader labels.

Maintained in
[MannDangrechiya/flutter-universal](https://github.com/MannDangrechiya/flutter-universal/tree/main/packages/flutter_glass_ui).

![flutter_glass_ui example](screenshots/glass_demo.png)

## Install

```bash
flutter pub add flutter_glass_ui
```

## Quick start

```dart
import 'package:flutter/material.dart';
import 'package:flutter_glass_ui/flutter_glass_ui.dart';

class Example extends StatelessWidget {
  const Example({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const StatusBadge(label: 'Active', color: Colors.green),
          const SizedBox(height: 16),
          GlassButton(
            label: 'Continue',
            semanticsLabel: 'Continue to the next step',
            tooltip: 'Go forward',
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
```

The glass effect uses `BackdropFilter`, so there must be something colourful or
an image behind the card. On a plain white screen the blur is invisible.

## What is inside

| Widget | Key parameters |
|---|---|
| `GlassCard` | `child`, `borderRadius`, `padding`. Blurred 10 px frost with a white tint and border. |
| `GlassButton` | `label`, `onPressed` (`null` disables it), `borderRadius`, `padding`, `semanticsLabel`, `tooltip`. |
| `PressableScale` | `child`, `onTap`, `scale` (default `0.96`). Animates down while pressed and back on release or cancel. |
| `StatusBadge` | `label`, `color`, `fontSize`, `maxLines`, `semanticsLabel`. Ellipsizes instead of overflowing. |
| `WindowSize` / `AppBreakpoints` | `WindowSize.of(width)`, `WindowSize.ofContext(context)`, `isMobile`, `isTablet`, `isDesktop`, `classify`. Breakpoints: 600 and 1024 px. |

## Accessibility

When you pass `semanticsLabel`, it replaces the visible text for screen readers
instead of adding to it. A badge with label `Active` and semantics
`Status: active` is announced once as "Status: active".

## Rules to know

- Blur is expensive on low-end devices. Test on a real phone before shipping
  large lists of glass cards.
- The components follow the ambient `Theme` text styles; no theme extension is
  required.
- Flutter 3.24 or newer is required.

## Example

A runnable app is in [`example/`](example/).

## Requirements

- Flutter 3.24 or newer.
- Dart SDK 3.6 or newer.
- No runtime dependencies beyond the Flutter SDK.

## Platforms

Android, iOS, web, Windows, macOS, and Linux. The components use only core
Flutter widgets.

## Related packages

- [`flutter_book_viewer`](https://pub.dev/packages/flutter_book_viewer) — book
  and collage layouts.
- [`flutter_universal_testing`](https://pub.dev/packages/flutter_universal_testing)
  — responsive viewport tests for these widgets.

## Issues and contributions

Report a bug or request a feature in the
[issue tracker](https://github.com/MannDangrechiya/flutter-universal/issues).
Read
[CONTRIBUTING.md](https://github.com/MannDangrechiya/flutter-universal/blob/main/CONTRIBUTING.md)
before you open a pull request.

## License

MIT — see [LICENSE](LICENSE) and [CHANGELOG](CHANGELOG.md).

## FAQ & Troubleshooting

- **Why can't I see the glass blur?** `BackdropFilter` blurs widgets painted *behind* the card. On a solid white `Scaffold`, place a gradient, image, or colorful surface behind `GlassCard` / `GlassButton`.
- **How do I customize tint or blur?** Pass `tintColor`, `borderColor`, and `blur` to `GlassCard` or `GlassButton`.
