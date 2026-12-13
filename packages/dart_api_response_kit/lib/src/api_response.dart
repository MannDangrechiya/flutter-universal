import 'api_exception.dart';

/// Typed wrapper for an HTTP/API response.
class ApiResponse<T> {
  /// Creates an [ApiResponse].
  const ApiResponse({
    required this.statusCode,
    this.data,
    this.message,
  });

  /// Convenience constructor for a 200 OK response.
  const ApiResponse.ok(T this.data)
      : statusCode = 200,
        message = null;

  /// HTTP status code.
  final int statusCode;

  /// Parsed response payload.
  final T? data;

  /// Optional status or error message.
  final String? message;

  /// Returns `true` for 2xx status codes.
  bool get isOk => statusCode >= 200 && statusCode < 300;

  /// Returns `true` for 4xx client-error status codes.
  bool get isClientError => statusCode >= 400 && statusCode < 500;

  /// Returns `true` for 5xx server-error status codes.
  bool get isServerError => statusCode >= 500 && statusCode < 600;

  /// Returns `true` when the server responded with 429 Too Many Requests.
  bool get isRateLimited => statusCode == 429;

  /// Returns a copy of this response with the given fields replaced.
  ApiResponse<T> copyWith({
    int? statusCode,
    T? data,
    String? message,
  }) =>
      ApiResponse<T>(
        statusCode: statusCode ?? this.statusCode,
        data: data ?? this.data,
        message: message ?? this.message,
      );

  /// Returns the response [data] if it is non-null, otherwise throws an
  /// [ApiException] carrying the response's status code and message.
  T dataOrThrow() {
    final T? value = data;
    if (value != null) return value;
    throw ApiException(message ?? 'No data', statusCode: statusCode);
  }

  /// Branches on whether the response was successful.
  ///
  /// Calls [ok] for 2xx responses and [error] for everything else.
  R when<R>({
    required R Function(ApiResponse<T>) ok,
    required R Function(ApiResponse<T>) error,
  }) =>
      isOk ? ok(this) : error(this);

  @override
  String toString() => 'ApiResponse(statusCode: $statusCode, data: $data, '
      'message: $message)';
}
