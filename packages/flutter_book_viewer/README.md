# flutter_book_viewer

[![pub.dev](https://img.shields.io/pub/v/flutter_book_viewer.svg)](https://pub.dev/packages/flutter_book_viewer)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Flutter widgets for photo books: a swipeable page viewer with optional
two-page spreads, normalized collage layouts with ready-made templates, and a
page indicator that never overflows.

Maintained in
[MannDangrechiya/flutter-universal](https://github.com/MannDangrechiya/flutter-universal/tree/main/packages/flutter_book_viewer).

![flutter_book_viewer example](screenshots/book_demo.png)

## Install

```bash
flutter pub add flutter_book_viewer
```

## Quick start

```dart
import 'package:flutter/material.dart';
import 'package:flutter_book_viewer/flutter_book_viewer.dart';

class Book extends StatelessWidget {
  const Book({super.key});

  @override
  Widget build(BuildContext context) {
    return BookFlipViewer(
      twoPageSpread: true,
      config: const BookPageConfig(
        aspectRatio: 1.4,
        backgroundColor: Colors.white,
      ),
      onPageChanged: (firstPage) => print('spread starts at $firstPage'),
      pages: const [
        Center(child: Text('Cover')),
        Center(child: Text('Page 1')),
        Center(child: Text('Page 2')),
        Center(child: Text('Page 3')),
      ],
    );
  }
}
```

Collage layout from slots:

```dart
CollageGrid(
  slots: CollageTemplates.quad(),
  padding: const EdgeInsets.all(4),
  children: [
    Image.network(url1, fit: BoxFit.cover),
    Image.network(url2, fit: BoxFit.cover),
    Image.network(url3, fit: BoxFit.cover),
    Image.network(url4, fit: BoxFit.cover),
  ],
)
```

## What is inside

| Widget | What it does |
|---|---|
| `BookFlipViewer` | `PageView`-based viewer. `pages`, `config`, `onPageChanged`, `scrollDirection`, `physics`, `initialPage`, `controller`, `twoPageSpread`. Wraps the pages in an `AspectRatio`. |
| `BookPageConfig` | `aspectRatio`, `padding`, `backgroundColor`, `copyWith`. |
| `CollageSlot` | Normalized rectangle (`left`, `top`, `width`, `height` in 0..1) with `copyWith`, `right`, `bottom`, equality. |
| `CollageTemplates` | `twoUp()`, `threeUp()`, `quad()`, `hero()` — layouts with a 1% gap. |
| `CollageGrid` | `slots`, `children`, `aspectRatio`, `padding`. Uses `LayoutBuilder` + `Stack`, so tiles scale with the available width. |
| `PageIndicator` | `count`, `activeIndex`, `onTap`, `activeColor`, `inactiveColor`, `dotSize`. Wraps to a second row instead of overflowing. |

### Index rules

- With `twoPageSpread: false`, `onPageChanged` reports the page index (`0`, `1`,
  `2`, ...).
- With `twoPageSpread: true`, each `PageView` page shows two book pages and
  `onPageChanged` reports the first index of the spread (`0`, `2`, `4`, ...).
  It is not called for the first build.
- `CollageSlot` throws `ArgumentError` with the violated bound when a slot does
  not fit the unit square, and `CollageGrid` throws when the slot and child
  counts differ.

## Rules to know

- There is no page-curl animation yet. Pages slide, as `PageView` does.
- `aspectRatio` works when the parent gives loose constraints. Inside a tightly
  sized box, the parent wins, as with any `AspectRatio`.
- Spread mode assumes horizontal reading order.

## Example

A runnable app is in [`example/`](example/).

## Requirements

- Flutter 3.24 or newer.
- Dart SDK 3.6 or newer.
- No runtime dependencies beyond the Flutter SDK.

## Platforms

Android, iOS, web, Windows, macOS, and Linux. The widgets use only core
Flutter widgets.

## Related packages

- [`flutter_glass_ui`](https://pub.dev/packages/flutter_glass_ui) — glass
  buttons, cards, and badges.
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

- **`CollageGrid` throws `ArgumentError`:** Ensure `slots.length == children.length` and every `CollageSlot` satisfies `0 <= left, top` and `left + width <= 1`, `top + height <= 1`.
- **Available templates:** `CollageTemplates.twoUp()`, `threeUp()`, `quad()`, `hero()`, `fiveUp()`, and `sixUp()`.
