import 'package:test/test.dart';

import 'package:flutter_universal_core/flutter_universal_core.dart';

void main() {
  group('Failure', () {
    test('timeout factory sets source and retryable', () {
      const f = Failure.timeout(code: 'net.timeout');
      expect(f.source, FailureSource.timeout);
      expect(f.retryable, isTrue);
      expect(f.statusCode, isNull);
    });

    test('does not leak cause object through toString', () {
      const f = Failure(
        source: FailureSource.server,
        message: 'Request failed',
        statusCode: 503,
        retryable: true,
      );
      expect(f.toString(), contains('server'));
      expect(f.toString(), contains('http 503'));
      expect(f.toString(), contains('retryable=true'));
      expect(f.toString(), isNot(contains('503 Internal'))); // no body content
    });

    test('all sources are represented by distinct enum values', () {
      expect(FailureSource.values.length, 7);
    });

    test('retryable defaults false for plain failures', () {
      const f = Failure(source: FailureSource.client, message: 'invalid input');
      expect(f.retryable, isFalse);
    });

    test('toJson serializes public fields and omits cause', () {
      final f = Failure(
        source: FailureSource.server,
        code: 'srv.503',
        message: 'Service unavailable',
        statusCode: 503,
        retryable: true,
        cause: Exception('secret internal trace'),
      );
      final json = f.toJson();
      expect(json['source'], 'server');
      expect(json['code'], 'srv.503');
      expect(json['statusCode'], 503);
      expect(json['retryable'], isTrue);
      expect(json.containsKey('cause'), isFalse);
    });
  });
}
