## 0.2.0 - 2026-12-13

- Split the single library file into `lib/src/` modules (`result`, `exception`,
  `money`, `phone_validator`, `logger`); the package import is unchanged.
- Added `NetworkException`, `StorageException`, and `ValidationException` to the
  `AppException` hierarchy.
- Added `LogLevel` and the `AppLoggerSink` extension for structured logging.
- Added `SuccessValueExtension` / `FailureValueExtension` helpers on `Result`.
- Expanded the test suite to 66 tests; analyzer clean under `lints: ^6.0.0`.
- Raised the SDK floor to Dart 3.6.

## 0.1.0 - 2026-12-02

- Initial release with `Result`, `AppException`, `Money`, `PhoneValidator`, and
  `AppLogger`.
