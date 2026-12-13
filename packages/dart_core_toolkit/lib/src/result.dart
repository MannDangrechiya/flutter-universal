/// A discriminated union representing either a successful value or an error.
///
/// [Result] forces callers to explicitly handle both outcomes, avoiding
/// silently swallowed exceptions. Use [Success] to wrap a value and
/// [Failure] to wrap an error of type [E].
///
/// ```dart
/// final result = parsePort('8080');
/// final output = result.fold(
///   (port) => 'port: $port',
///   (error) => 'failed: $error',
/// );
/// ```
sealed class Result<T, E> {
  /// Creates a [Result] instance. Prefer [Success] or [Failure] directly.
  const Result();

  /// Returns `true` if this result is a [Success].
  bool get isSuccess => this is Success<T, E>;

  /// Returns `true` if this result is a [Failure].
  bool get isFailure => this is Failure<T, E>;

  /// Transforms the success value if present.
  R fold<R>(R Function(T value) onSuccess, R Function(E error) onFailure) {
    return switch (this) {
      Success(:final value) => onSuccess(value),
      Failure(:final error) => onFailure(error),
    };
  }

  /// Maps the success value with [transform], leaving errors untouched.
  ///
  /// On a [Failure] the same error is returned unchanged.
  Result<R, E> map<R>(R Function(T value) transform) {
    return switch (this) {
      Success(:final value) => Success<R, E>(transform(value)),
      Failure(:final error) => Failure<R, E>(error),
    };
  }

  /// Maps the error value with [transform], leaving successes untouched.
  ///
  /// On a [Success] the same value is returned unchanged.
  Result<T, R> mapError<R>(R Function(E error) transform) {
    return switch (this) {
      Success(:final value) => Success<T, R>(value),
      Failure(:final error) => Failure<T, R>(transform(error)),
    };
  }

  /// Returns the success value, or `null` if this is a [Failure].
  T? getOrNull() => switch (this) {
        Success(:final value) => value,
        Failure() => null,
      };

  /// Returns the error value, or `null` if this is a [Success].
  E? errorOrNull() => switch (this) {
        Success() => null,
        Failure(:final error) => error,
      };

  /// Returns the success value, or [fallback] if this is a [Failure].
  T unwrapOr(T fallback) => switch (this) {
        Success(:final value) => value,
        Failure() => fallback,
      };

  /// Runs [body] and captures any thrown [Object] as a [Failure].
  ///
  /// The thrown error is converted to [E] using [toError].
  static Result<T, E> guard<T, E>(
    T Function() body, {
    required E Function(Object error) toError,
  }) {
    try {
      return Success<T, E>(body());
    } catch (error) {
      return Failure<T, E>(toError(error));
    }
  }

  /// Async counterpart of [guard]: awaits [body] and captures any thrown
  /// [Object] as a [Failure], converted via [toError].
  static Future<Result<T, E>> guardAsync<T, E>(
    Future<T> Function() body, {
    required E Function(Object error) toError,
  }) async {
    try {
      return Success<T, E>(await body());
    } catch (error) {
      return Failure<T, E>(toError(error));
    }
  }
}

/// A successful [Result] containing [value].
final class Success<T, E> extends Result<T, E> {
  /// Creates a [Success] result.
  const Success(this.value);

  /// The wrapped value.
  final T value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Success<T, E> && other.value == value;

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() => 'Success($value)';
}

/// A failed [Result] containing [error].
final class Failure<T, E> extends Result<T, E> {
  /// Creates a [Failure] result.
  const Failure(this.error);

  /// The wrapped error.
  final E error;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Failure<T, E> && other.error == error;

  @override
  int get hashCode => Object.hash(runtimeType, error);

  @override
  String toString() => 'Failure($error)';
}

/// Extension to lift any value into a [Success] result.
extension SuccessValueExtension<T> on T {
  /// Wraps this value in a [Success] with error type [E].
  Result<T, E> toSuccess<E>() => Success<T, E>(this);
}

/// Extension to lift any error value into a [Failure] result.
extension FailureValueExtension<E> on E {
  /// Wraps this error in a [Failure] with success type [T].
  Result<T, E> toFailure<T>() => Failure<T, E>(this);
}
