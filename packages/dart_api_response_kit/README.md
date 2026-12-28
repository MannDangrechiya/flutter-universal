# dart_api_response_kit

[![pub.dev](https://img.shields.io/pub/v/dart_api_response_kit.svg)](https://pub.dev/packages/dart_api_response_kit)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Small networking models for Dart and Flutter: a typed `ApiResponse` envelope,
an `ApiException` with HTTP semantics, `PagedResult`, and a `RetryPolicy` with
exponential backoff. Zero dependencies — bring your own HTTP client.

Maintained in
[MannDangrechiya/flutter-universal](https://github.com/MannDangrechiya/flutter-universal/tree/main/packages/dart_api_response_kit).

## Install

```bash
dart pub add dart_api_response_kit
```

## Quick start

```dart
import 'package:dart_api_response_kit/dart_api_response_kit.dart';

Future<void> main() async {
  final response = ApiResponse.ok({'status': 'ready'});
  print(response.isOk); // true

  final user = ApiResponse<Map<String, dynamic>>(
    statusCode: 404,
    message: 'No such user',
  );
  print(user.isClientError); // true

  final retried = await RetryPolicy.run(
    () async => const ApiResponse.ok({'status': 'ready'}),
    policy: const RetryPolicy(
      maxAttempts: 3,
      initialDelay: Duration(milliseconds: 200),
    ),
    onRetry: (attempt, delay) => print('retry $attempt in $delay'),
  );
  print(retried.isOk); // true
}
```

## What is inside

| Type | What it does |
|---|---|
| `ApiResponse<T>` | HTTP status plus typed `data` and optional `message`. `ApiResponse.ok(data)` for 200; `isOk`, `isClientError`, `isServerError`, `isRateLimited`, `copyWith`, `dataOrThrow`. |
| `ApiException` | Exception with `statusCode` and helpers: `isUnauthorized`, `isForbidden`, `isNotFound`, `isRateLimited`, `isServerError`. `ApiException.fromStatusCode(code)` builds a default message. |
| `PagedResult<T>` | `items`, `page`, `totalPages`, `hasNextPage`, `hasPreviousPage`, `nextPage`, `previousPage`, `copyWith`, `empty()`, `fromCount()`. |
| `RetryPolicy` | `maxAttempts`, `initialDelay`, `backoffFactor`, `maxDelay`, `delayForAttempt()` and the static `RetryPolicy.run()`. |

### Retry behaviour

`RetryPolicy.run(body)` calls `body` until it succeeds or the attempts run out,
then rethrows the last error. Delays grow as
`min(initialDelay * backoffFactor^attempt, maxDelay)`. With `backoffFactor: 1`
the delay stays linear.

Options:

- `shouldRetry: (error) => bool` — stop early for errors you cannot fix.
- `onRetry: (attempt, delay)` — observe retries.
- `sleep: (duration) async {}` — inject a no-op sleep in tests.

## Rules to know

- The package does not open sockets. It models results and retries; you supply
  the HTTP client.
- `ApiResponse.ok` always uses status code `200`.
- `RetryPolicy.run` retries on any thrown object unless `shouldRetry` says no.

## Example

A runnable example is in [`example/main.dart`](example/main.dart).

## Requirements

- Dart SDK 3.6 or newer.
- No runtime dependencies. Add `package:http` or Dio yourself.

## Platforms

Pure Dart, so it runs on Android, iOS, web, Windows, macOS, Linux, and in
server or CLI code.

## Related packages

- [`dart_core_toolkit`](https://pub.dev/packages/dart_core_toolkit) — `Result`,
  exceptions, and logging that pair with these models.
- [`flutter_universal_core`](https://pub.dev/packages/flutter_universal_core) —
  the normalized `Failure` contract.

## Issues and contributions

Report a bug or request a feature in the
[issue tracker](https://github.com/MannDangrechiya/flutter-universal/issues).
Read
[CONTRIBUTING.md](https://github.com/MannDangrechiya/flutter-universal/blob/main/CONTRIBUTING.md)
before you open a pull request.

## License

MIT — see [LICENSE](LICENSE) and [CHANGELOG](CHANGELOG.md).

## FAQ & Troubleshooting

- **Should I retry `POST` requests?** Only retry idempotent operations (`GET`, `PUT`, `DELETE`, or `POST` with an idempotency key). Pass `shouldRetry` to `RetryPolicy.run` to opt out of non-idempotent mutations or `4xx` client errors.
- **How do I use `Retry-After` headers?** Call `RetryPolicy.parseRetryAfter(headers['retry-after'])` to parse integer-second delays into a `Duration`.
