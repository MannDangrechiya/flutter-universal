## 0.3.0 - 2026-12-28

- Added `jitter` (`bool jitter = false`) and optional `Random? random` to
  `RetryPolicy.delayForAttempt`.
- Added pure Dart, WASM-safe `RetryPolicy.parseRetryAfter(String? headerValue)`.
- Fixed README Quick Start snippet and added FAQ & Troubleshooting.
- Expanded unit tests (60/60 passing).

## 0.2.1 - 2026-12-13

- Documentation: full README with requirements, API reference table, retry
  behaviour, runnable example, and links (the 0.2.0 archive shipped the short
  README).
- Metadata: `repository` now points at this package's folder in the monorepo,
  so pub.dev can verify the source location and award the pubspec points.

## 0.2.0 - 2026-12-13

- Split the single library file into `lib/src/` modules (`api_response`,
  `api_exception`, `paged_result`, `retry_policy`); the package import is
  unchanged.
- `RetryPolicy` now documents and tests exponential backoff with a `maxDelay`
  cap, a `shouldRetry` filter, an injectable sleep, and an `onRetry` callback.
- `ApiException` covers HTTP status semantics alongside transport failures.
- Expanded the test suite to 58 tests; analyzer clean under `lints: ^6.0.0`.
- Raised the SDK floor to Dart 3.6.

## 0.1.0 - 2026-12-02

- Initial release with `ApiResponse`, `ApiException`, `PagedResult`, and
  `RetryPolicy`.
