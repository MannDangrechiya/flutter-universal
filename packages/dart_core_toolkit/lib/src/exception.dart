/// A structured application exception with an optional error [code].
class AppException implements Exception {
  /// Creates an [AppException].
  const AppException(this.message, {this.code});

  /// Human-readable error message.
  final String message;

  /// Optional machine-readable error code.
  final String? code;

  @override
  String toString() =>
      code == null ? 'AppException: $message' : 'AppException($code): $message';
}

/// Exception raised for network or transport failures.
///
/// Optionally carries the HTTP [statusCode] when one is available.
class NetworkException extends AppException {
  /// Creates a [NetworkException].
  const NetworkException(super.message, {super.code, this.statusCode});

  /// HTTP status code associated with the failure, if any.
  final int? statusCode;

  @override
  String toString() {
    final status = statusCode == null ? '' : ' [$statusCode]';
    return code == null
        ? 'NetworkException$status: $message'
        : 'NetworkException($code)$status: $message';
  }
}

/// Exception raised when user-supplied input fails validation.
///
/// Carries the [field] name that failed validation.
class ValidationException extends AppException {
  /// Creates a [ValidationException] for [field] with a required [message].
  const ValidationException({
    required this.field,
    required String message,
    String? code,
  }) : super(message, code: code);

  /// Name of the field that failed validation.
  final String field;

  @override
  String toString() {
    return code == null
        ? 'ValidationException($field): $message'
        : 'ValidationException($code, $field): $message';
  }
}

/// Exception raised for persistence or storage failures.
class StorageException extends AppException {
  /// Creates a [StorageException].
  const StorageException(super.message, {super.code});
}
