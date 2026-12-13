import 'package:test/test.dart';

import 'package:dart_core_toolkit/dart_core_toolkit.dart';

void main() {
  group('Result basics', () {
    test('Success exposes value and flags', () {
      const result = Success<int, String>(42);
      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.value, 42);
    });

    test('Failure exposes error and flags', () {
      const result = Failure<int, String>('boom');
      expect(result.isFailure, isTrue);
      expect(result.isSuccess, isFalse);
      expect(result.error, 'boom');
    });

    test('fold maps the correct branch', () {
      const success = Success<int, String>(10);
      const failure = Failure<int, String>('err');
      expect(success.fold((v) => v * 2, (e) => -1), 20);
      expect(failure.fold((v) => v * 2, (e) => -1), -1);
    });
  });

  group('Result.map / mapError', () {
    test('map transforms success values only', () {
      const success = Success<int, String>(5);
      const failure = Failure<int, String>('bad');
      expect(success.map((v) => v + 1), const Success<int, String>(6));
      expect(failure.map((v) => v + 1), const Failure<int, String>('bad'));
    });

    test('mapError transforms errors only', () {
      const success = Success<int, String>(5);
      const failure = Failure<int, String>('bad');
      expect(
        success.mapError((e) => e.toUpperCase()),
        const Success<int, String>(5),
      );
      expect(
        failure.mapError((e) => e.toUpperCase()),
        const Failure<int, String>('BAD'),
      );
    });
  });

  group('Result.getOrNull / errorOrNull / unwrapOr', () {
    test('getOrNull returns value or null', () {
      expect(const Success<int, String>(7).getOrNull(), 7);
      expect(const Failure<int, String>('e').getOrNull(), isNull);
    });

    test('errorOrNull returns error or null', () {
      expect(const Success<int, String>(7).errorOrNull(), isNull);
      expect(const Failure<int, String>('e').errorOrNull(), 'e');
    });

    test('unwrapOr returns value or fallback', () {
      expect(const Success<int, String>(7).unwrapOr(0), 7);
      expect(const Failure<int, String>('e').unwrapOr(0), 0);
    });
  });

  group('Result.guard / guardAsync', () {
    test('guard captures a successful body', () {
      final result = Result.guard<int, String>(() => 3, toError: (e) => 'x');
      expect(result, const Success<int, String>(3));
    });

    test('guard catches sync exceptions', () {
      final result = Result.guard<int, String>(
        () => throw StateError('nope'),
        toError: (e) => e.toString(),
      );
      expect(result.isFailure, isTrue);
      expect(result.errorOrNull(), contains('nope'));
    });

    test('guardAsync captures a successful async body', () async {
      final result = await Result.guardAsync<int, String>(
        () async => 9,
        toError: (e) => 'x',
      );
      expect(result, const Success<int, String>(9));
    });

    test('guardAsync catches async failures', () async {
      final result = await Result.guardAsync<int, String>(
        () async => throw Exception('async fail'),
        toError: (e) => 'caught',
      );
      expect(result, const Failure<int, String>('caught'));
    });
  });

  group('extension lifting', () {
    test('toSuccess wraps a value', () {
      final result = 12.toSuccess<String>();
      expect(result, const Success<int, String>(12));
    });

    test('toFailure wraps an error', () {
      final result = 'oops'.toFailure<int>();
      expect(result, const Failure<int, String>('oops'));
    });
  });
}
