# dart_core_toolkit

[![pub.dev](https://img.shields.io/pub/v/dart_core_toolkit.svg)](https://pub.dev/packages/dart_core_toolkit)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Zero-dependency core utilities for Dart: a typed `Result`, an exception
hierarchy, a `Money` value object, phone-number validation, and structured
logging. Pure Dart — works in Flutter, CLI, and server code.

Maintained in
[MannDangrechiya/flutter-universal](https://github.com/MannDangrechiya/flutter-universal/tree/main/packages/dart_core_toolkit).

## Install

```bash
dart pub add dart_core_toolkit
```

## Quick start

```dart
import 'package:dart_core_toolkit/dart_core_toolkit.dart';

void main() {
  // Money
  final price = Money(cents: 1999, currency: 'USD');
  print(price.formatted); // USD 19.99
  final withTax = price + Money(cents: 200, currency: 'USD');
  print(withTax.majorUnits); // 21.99

  // Validation
  print(PhoneValidator.isValid('+14155552671')); // true
  print(PhoneValidator.normalize('+1 (415) 555-2671')); // +14155552671

  // Logging
  AppLogger.info('Price: ${price.formatted}');

  // Result
  final result = Result.guard<int, FormatException>(
    () => int.parse('42'),
    toError: (error) => error as FormatException,
  );
  print(result.unwrapOr(0)); // 42
  print(result.isSuccess); // true
}
```

## What is inside

| Type | What it does |
|---|---|
| `Result<T, E>`, `Success`, `Failure` | Typed success/failure instead of throwing. Helpers: `isSuccess`, `isFailure`, `getOrNull()`, `errorOrNull()`, `unwrapOr()`, `guard()`, `guardAsync()`, `toSuccess` / `toFailure` extensions. |
| `AppException`, `NetworkException`, `ValidationException`, `StorageException` | Exception hierarchy with `message` and `code`; `NetworkException` also carries `statusCode`. |
| `Money` | Integer minor units (cents) with `currency`, `formatted`, `majorUnits`, `fromMajor`, `Money.zero`, `+`, `-`, `*`, `compareTo`. |
| `PhoneValidator` | `isValid`, `isPossible`, `normalize`. |
| `AppLogger`, `LogLevel` | `debug`, `info`, `warn`, `error` with a tag; `setDefaultSink` and `setDefaultLevel` to redirect or filter output. |

## Rules to know

- `Money` arithmetic requires the same currency on both sides; a mismatch
  throws `ArgumentError`.
- `Money.fromMajor(1.999)` truncates to `199` cents.
- `PhoneValidator` checks shape only (7 to 15 digits, optional leading `+`).
  It cannot tell you whether a number is assigned or reachable.
- `AppLogger` writes to `print` by default. Set your own sink to send logs to a
  file or a backend.

## Example

A runnable example is in [`example/main.dart`](example/main.dart).

## Requirements

- Dart SDK 3.6 or newer.
- No runtime dependencies and no Flutter dependency.

## Platforms

Pure Dart, so it runs on Android, iOS, web, Windows, macOS, Linux, and in
server or CLI code.

## Related packages

- [`dart_api_response_kit`](https://pub.dev/packages/dart_api_response_kit) —
  HTTP response envelope, paging, and retry policy.
- [`flutter_universal_core`](https://pub.dev/packages/flutter_universal_core) —
  `Failure` and `Evidence` contracts.

## Issues and contributions

Report a bug or request a feature in the
[issue tracker](https://github.com/MannDangrechiya/flutter-universal/issues).
Read
[CONTRIBUTING.md](https://github.com/MannDangrechiya/flutter-universal/blob/main/CONTRIBUTING.md)
before you open a pull request.

## License

MIT — see [LICENSE](LICENSE) and [CHANGELOG](CHANGELOG.md).

## FAQ & Troubleshooting

- **Why does `Failure` collide with `flutter_universal_core`?** Both packages export a `Failure` class (`Failure<T, E>` vs `Failure`). Use `import 'package:flutter_universal_core/flutter_universal_core.dart' as fu;` when importing both in the same file.
- **Why does `Money.fromMajor(1.999)` return `199`?** By policy, `Money.fromMajor` and `Money.parse` truncate beyond two decimal places toward zero. Use `Money.parse('19.99')` for exact string parsing without binary float drift.
