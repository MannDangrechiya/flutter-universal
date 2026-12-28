import 'package:dart_api_response_kit/dart_api_response_kit.dart';
import 'package:test/test.dart';

/// No-op sleep so retry tests never wait real time.
Future<void> fakeSleep(Duration delay) async {}

void main() {
  group('RetryPolicy.delayForAttempt', () {
    test('linear behavior when backoffFactor == 1', () {
      const policy = RetryPolicy(
        maxAttempts: 5,
        initialDelay: Duration(milliseconds: 100),
        backoffFactor: 1,
      );
      expect(policy.delayForAttempt(0), const Duration(milliseconds: 100));
      expect(policy.delayForAttempt(1), const Duration(milliseconds: 200));
      expect(policy.delayForAttempt(2), const Duration(milliseconds: 300));
      expect(policy.delayForAttempt(4), const Duration(milliseconds: 500));
    });

    test('exponential delays with factor 2.0', () {
      const policy = RetryPolicy(
        maxAttempts: 4,
        initialDelay: Duration(milliseconds: 250),
        backoffFactor: 2.0,
      );
      expect(policy.delayForAttempt(0), const Duration(milliseconds: 250));
      expect(policy.delayForAttempt(1), const Duration(milliseconds: 500));
      expect(policy.delayForAttempt(2), const Duration(seconds: 1));
    });

    test('non-2 factors scale accordingly', () {
      const policy = RetryPolicy(
        initialDelay: Duration(seconds: 1),
        backoffFactor: 3.0,
      );
      expect(policy.delayForAttempt(1), const Duration(seconds: 3));
      expect(policy.delayForAttempt(2), const Duration(seconds: 9));
    });

    test('delay is capped at maxDelay', () {
      const policy = RetryPolicy(
        initialDelay: Duration(seconds: 2),
        backoffFactor: 2.0,
        maxDelay: Duration(seconds: 5),
      );
      expect(policy.delayForAttempt(0), const Duration(seconds: 2));
      expect(policy.delayForAttempt(1), const Duration(seconds: 4));
      expect(policy.delayForAttempt(2), const Duration(seconds: 5));
      expect(policy.delayForAttempt(10), const Duration(seconds: 5));
    });

    test('defaults are sensible', () {
      const policy = RetryPolicy();
      expect(policy.maxAttempts, 3);
      expect(policy.initialDelay, const Duration(milliseconds: 300));
      expect(policy.backoffFactor, 2.0);
      expect(policy.maxDelay, const Duration(seconds: 10));
    });
  });

  group('RetryPolicy.run', () {
    test('returns the body result on first success', () async {
      var calls = 0;
      final result = await RetryPolicy.run<int>(
        () async {
          calls++;
          return 42;
        },
        sleep: fakeSleep,
      );
      expect(result, 42);
      expect(calls, 1);
    });

    test('retries until success and counts attempts', () async {
      var calls = 0;
      final retries = <int>[];
      final result = await RetryPolicy.run<String>(
        () async {
          calls++;
          if (calls < 3) throw StateError('transient $calls');
          return 'done';
        },
        policy: const RetryPolicy(maxAttempts: 5),
        onRetry: (attempt, _) => retries.add(attempt),
        sleep: fakeSleep,
      );
      expect(result, 'done');
      expect(calls, 3);
      expect(retries, [0, 1]);
    });

    test('rethrows after exhausting all attempts', () async {
      var calls = 0;
      await expectLater(
        RetryPolicy.run<int>(
          () async {
            calls++;
            throw Exception('always fails');
          },
          policy: const RetryPolicy(maxAttempts: 3),
          sleep: fakeSleep,
        ),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('always fails'),
        )),
      );
      expect(calls, 3);
    });

    test('onRetry receives attempt index and computed delay', () async {
      final seen = <(int, Duration)>[];
      await expectLater(
        RetryPolicy.run<int>(
          () async => throw Exception('x'),
          policy: const RetryPolicy(
            maxAttempts: 3,
            initialDelay: Duration(milliseconds: 100),
            backoffFactor: 2.0,
          ),
          onRetry: (attempt, delay) => seen.add((attempt, delay)),
          sleep: fakeSleep,
        ),
        throwsA(anything),
      );
      expect(seen, [
        (0, const Duration(milliseconds: 100)),
        (1, const Duration(milliseconds: 200)),
      ]);
    });

    test('shouldRetry filters which errors are retried', () async {
      var calls = 0;
      final network = Exception('network');
      await expectLater(
        RetryPolicy.run<int>(
          () async {
            calls++;
            throw network;
          },
          policy: const RetryPolicy(maxAttempts: 5),
          shouldRetry: (error) => identical(error, network) && calls < 2,
          sleep: fakeSleep,
        ),
        throwsA(same(network)),
      );
      expect(calls, 2);
    });

    test('shouldRetry false on first failure rethrows immediately', () async {
      var calls = 0;
      final error = StateError('fatal');
      await expectLater(
        RetryPolicy.run<int>(
          () async {
            calls++;
            throw error;
          },
          shouldRetry: (_) => false,
          sleep: fakeSleep,
        ),
        throwsA(same(error)),
      );
      expect(calls, 1);
    });

    test('injected sleep receives each computed delay', () async {
      final delays = <Duration>[];
      await expectLater(
        RetryPolicy.run<int>(
          () async => throw Exception('x'),
          policy: const RetryPolicy(
            maxAttempts: 4,
            initialDelay: Duration(milliseconds: 10),
            backoffFactor: 2.0,
          ),
          sleep: (d) async {
            delays.add(d);
          },
        ),
        throwsA(anything),
      );
      expect(delays, [
        const Duration(milliseconds: 10),
        const Duration(milliseconds: 20),
        const Duration(milliseconds: 40),
      ]);
    });

    test('retry delay is capped by maxDelay during run', () async {
      final delays = <Duration>[];
      var calls = 0;
      await expectLater(
        RetryPolicy.run<int>(
          () async {
            calls++;
            throw Exception('x');
          },
          policy: const RetryPolicy(
            maxAttempts: 4,
            initialDelay: Duration(seconds: 4),
            maxDelay: Duration(seconds: 6),
          ),
          sleep: (d) async {
            delays.add(d);
          },
        ),
        throwsA(anything),
      );
      expect(calls, 4);
      expect(delays, [
        const Duration(seconds: 4),
        const Duration(seconds: 6),
        const Duration(seconds: 6),
      ]);
    });

    test('default sleep actually waits via Future.delayed', () async {
      final sw = Stopwatch()..start();
      var calls = 0;
      await expectLater(
        RetryPolicy.run<int>(
          () async {
            calls++;
            throw StateError('fail');
          },
          policy: const RetryPolicy(
            maxAttempts: 2,
            initialDelay: Duration(milliseconds: 40),
          ),
        ),
        throwsA(anything),
      );
      sw.stop();
      expect(calls, 2);
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(40));
    });

    test('body can be a Future already in flight', () async {
      final result = await RetryPolicy.run<int>(
        () => Future<int>.value(7),
        sleep: fakeSleep,
      );
      expect(result, 7);
    });

    test('jitter scales delay within 50%..100% of capped backoff', () {
      const policy = RetryPolicy(
        initialDelay: Duration(milliseconds: 100),
        backoffFactor: 2.0,
        jitter: true,
      );
      for (var i = 0; i < 10; i++) {
        final d = policy.delayForAttempt(1);
        expect(d.inMilliseconds, inInclusiveRange(100, 200));
      }
    });

    test('parseRetryAfter parses integer seconds and rejects invalid inputs',
        () {
      expect(RetryPolicy.parseRetryAfter('5'), const Duration(seconds: 5));
      expect(RetryPolicy.parseRetryAfter(' 0 '), Duration.zero);
      expect(RetryPolicy.parseRetryAfter(null), isNull);
      expect(RetryPolicy.parseRetryAfter('-1'), isNull);
      expect(RetryPolicy.parseRetryAfter('abc'), isNull);
    });
  });
}
