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
