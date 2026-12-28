## 0.3.0 - 2026-12-28

- Added `Money.parse(String input, {String defaultCurrency = 'USD'})` for exact
  decimal string parsing without floating-point drift or `intl` dependency.
- Fixed `PhoneValidator.isPossible` so the leading `+` is not counted as a
  digit (E.164 `7..15` digit check).
- Fixed `Money.fromMajor` IEEE-754 float-drift compensation and documented the
  truncation-toward-zero policy.
- Expanded unit tests (68/68 passing) and added README FAQ & Troubleshooting.

## 0.2.1 - 2026-12-13

- Documentation: full README with requirements, API reference table, runnable
  example, and links (the 0.2.0 archive shipped the short README).
- Metadata: `repository` now points at this package's folder in the monorepo,
  so pub.dev can verify the source location and award the pubspec points.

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
