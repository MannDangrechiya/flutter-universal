/// Exception thrown when an API request fails.
class ApiException implements Exception {
  /// Creates an [ApiException].
  const ApiException(this.message, {this.statusCode});

  /// Error description.
  final String message;

  /// Optional HTTP status code.
  final int? statusCode;

  /// Returns `true` for 401 Unauthorized errors.
  bool get isUnauthorized => statusCode == 401;

  /// Returns `true` for 403 Forbidden errors.
  bool get isForbidden => statusCode == 403;

  /// Returns `true` for 404 Not Found errors.
  bool get isNotFound => statusCode == 404;

  /// Returns `true` for 429 Too Many Requests errors.
  bool get isRateLimited => statusCode == 429;

  /// Returns `true` for 5xx server-error status codes.
  bool get isServerError => statusCode != null && statusCode! >= 500;

  /// Creates an [ApiException] for an HTTP [statusCode] with a sensible
  /// default [message] when none is supplied.
  static ApiException fromStatusCode(int statusCode, {String? message}) {
    final String defaultMessage = switch (statusCode) {
      400 => 'Bad request',
      401 => 'Unauthorized',
      403 => 'Forbidden',
      404 => 'Not found',
      408 => 'Request timeout',
      409 => 'Conflict',
      429 => 'Too many requests',
      500 => 'Internal server error',
      501 => 'Not implemented',
      502 => 'Bad gateway',
      503 => 'Service unavailable',
      504 => 'Gateway timeout',
      _ when statusCode >= 500 => 'Server error',
      _ when statusCode >= 400 => 'Request failed',
      _ => 'Request failed',
    };
    return ApiException(message ?? defaultMessage, statusCode: statusCode);
  }

  @override
  String toString() => statusCode == null
      ? 'ApiException: $message'
      : 'ApiException($statusCode): $message';
}
