import 'dart:math';

/// Configuration for retrying transient network failures with exponential
/// backoff.
class RetryPolicy {
  /// Creates a [RetryPolicy].
  const RetryPolicy({
    this.maxAttempts = 3,
    this.initialDelay = const Duration(milliseconds: 300),
    this.backoffFactor = 2.0,
    this.maxDelay = const Duration(seconds: 10),
  });

  /// Maximum number of attempts before failing.
  final int maxAttempts;

  /// Initial delay before the first retry.
  final Duration initialDelay;

  /// Multiplier applied to the delay on each successive retry.
  ///
  /// A value of `1` keeps the original linear backoff behavior.
  final double backoffFactor;

  /// Upper bound for any single computed delay.
  final Duration maxDelay;

  /// Computes the backoff delay for a given zero-based [attempt].
  ///
  /// With [backoffFactor] `> 1` the delay grows exponentially:
  /// `min(initialDelay * backoffFactor^attempt, maxDelay)`. With
  /// [backoffFactor] `== 1` the delay stays linear:
  /// `initialDelay * (attempt + 1)`.
  Duration delayForAttempt(int attempt) {
    if (backoffFactor == 1) {
      // Preserve the original linear behavior: initialDelay * (attempt + 1).
      return _cap(initialDelay * (attempt + 1));
    }
    return _cap(initialDelay * pow(backoffFactor, attempt).toDouble());
  }

  Duration _cap(Duration delay) => delay > maxDelay ? maxDelay : delay;

  /// Runs [body], retrying it while attempts remain and [shouldRetry]
  /// (which defaults to retrying on any thrown object) returns `true`.
  ///
  /// [onRetry] is invoked before each retry with the zero-based attempt
  /// number and the computed delay. [sleep] is awaited between attempts and
  /// defaults to [Future.delayed]; inject a no-op in tests to avoid real
  /// delays. When all attempts are exhausted the last error is rethrown.
  static Future<T> run<T>(
    Future<T> Function() body, {
    RetryPolicy policy = const RetryPolicy(),
    bool Function(Object error)? shouldRetry,
    void Function(int attempt, Duration delay)? onRetry,
    Future<void> Function(Duration delay)? sleep,
  }) async {
    if (policy.maxAttempts < 1) {
      throw ArgumentError.value(
        policy.maxAttempts,
        'maxAttempts',
        'must be at least 1',
      );
    }
    final Future<void> Function(Duration) wait =
        sleep ?? ((Duration delay) => Future<void>.delayed(delay));
    for (int attempt = 0; attempt < policy.maxAttempts; attempt++) {
      try {
        return await body();
      } catch (error) {
        final bool retry = shouldRetry?.call(error) ?? true;
        if (!retry || attempt == policy.maxAttempts - 1) rethrow;
        final Duration delay = policy.delayForAttempt(attempt);
        onRetry?.call(attempt, delay);
        await wait(delay);
      }
    }
    // Unreachable when maxAttempts >= 1; kept for exhaustiveness.
    throw StateError('RetryPolicy.run exhausted all attempts.');
  }

  @override
  String toString() => 'RetryPolicy(maxAttempts: $maxAttempts, '
      'initialDelay: $initialDelay, backoffFactor: $backoffFactor, '
      'maxDelay: $maxDelay)';
}
