/// A normalized, recoverable failure contract for Dart/Flutter clients.
///
/// Transport, parse, and domain errors are converted into this type at a
/// repository (or other innermost) boundary, per FU-NET-001. Widgets and
/// state containers never branch on raw HTTP status codes or exception types;
/// they receive [Failure]s.
library;

/// Source of a failure, kept deliberately coarse so it maps onto any
/// transport (HTTP, GraphQL, WebSockets, local stores).
enum FailureSource {
  /// No connection could be established (connect phase).
  network,

  /// A connection or response timed out.
  timeout,

  /// The server answered with an error status.
  server,

  /// The server answered but the payload could not be parsed/validated.
  malformed,

  /// The request was rejected locally (validation, cancellation by policy).
  client,

  /// Any failure from a local store (database, cache, file).
  storage,

  /// The failure came from elsewhere (platform channel, unknown origin).
  unknown,
}

/// A domain-level failure with the information a UI needs to decide how to
/// present it and whether a retry makes sense.
class Failure {
  /// Creates a failure.
  const Failure({
    required this.source,
    required this.message,
    this.code,
    this.statusCode,
    this.retryable = false,
    this.cause,
    this.details,
  });

  /// Timeout-shaped failure: [source] is [FailureSource.timeout] and the
  /// failure is [retryable] by definition (bounded retries remain the
  /// caller's responsibility per FU-NET-001).
  const Failure.timeout({
    this.code,
    this.statusCode,
    this.cause,
    this.details,
  })  : source = FailureSource.timeout,
        message = 'Request timed out',
        retryable = true;

  /// Coarse origin of the failure. Never contains sensitive payloads.
  final FailureSource source;

  /// Stable, machine-readable code, e.g. `auth.expired`, `db.migration`.
  /// May be null when nothing reliable is available.
  final String? code;

  /// Human-presentable description.
  /// MUST NOT embed secrets, tokens, URLs with credentials, or personal data.
  final String message;

  /// HTTP status when the failure originated from an HTTP-shaped source.
  final int? statusCode;

  /// True when re-attempting the same operation may plausibly succeed.
  /// Retries remain bounded and idempotency-aware per FU-NET-001 regardless.
  final bool retryable;

  /// Original object (typically an exception) for logging/debugging only.
  /// MUST NOT be surfaced to end users.
  final Object? cause;

  /// Additional, non-sensitive diagnostic context.
  final Map<String, Object?>? details;

  /// Returns a JSON-safe map of this failure, omitting [cause] so internal
  /// exceptions are never accidentally surfaced.
  Map<String, Object?> toJson() => {
        'source': source.name,
        if (code != null) 'code': code,
        'message': message,
        if (statusCode != null) 'statusCode': statusCode,
        'retryable': retryable,
        if (details != null) 'details': details,
      };

  /// Returns a brief, non-sensitive representation for logs.
  @override
  String toString() => 'Failure(${source.name}'
      '${code == null ? '' : ', $code'}'
      '${statusCode == null ? '' : ', http $statusCode'}'
      ', retryable=$retryable)';
}
