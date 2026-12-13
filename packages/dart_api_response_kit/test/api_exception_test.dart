import 'package:dart_api_response_kit/dart_api_response_kit.dart';
import 'package:test/test.dart';

void main() {
  group('ApiException basics', () {
    test('stores message and statusCode', () {
      const e = ApiException('oops', statusCode: 500);
      expect(e.message, 'oops');
      expect(e.statusCode, 500);
    });

    test('statusCode is optional', () {
      const e = ApiException('oops');
      expect(e.statusCode, isNull);
    });

    test('toString includes status code when present', () {
      const e = ApiException('oops', statusCode: 404);
      expect(e.toString(), 'ApiException(404): oops');
    });

    test('toString omits status code when absent', () {
      const e = ApiException('oops');
      expect(e.toString(), 'ApiException: oops');
    });

    test('implements Exception', () {
      const e = ApiException('oops');
      expect(e, isA<Exception>());
    });
  });

  group('ApiException status getters', () {
    test('isUnauthorized only for 401', () {
      expect(const ApiException('x', statusCode: 401).isUnauthorized, isTrue);
      expect(const ApiException('x', statusCode: 400).isUnauthorized, isFalse);
      expect(const ApiException('x').isUnauthorized, isFalse);
    });

    test('isForbidden only for 403', () {
      expect(const ApiException('x', statusCode: 403).isForbidden, isTrue);
      expect(const ApiException('x', statusCode: 401).isForbidden, isFalse);
      expect(const ApiException('x').isForbidden, isFalse);
    });

    test('isNotFound only for 404', () {
      expect(const ApiException('x', statusCode: 404).isNotFound, isTrue);
      expect(const ApiException('x', statusCode: 400).isNotFound, isFalse);
      expect(const ApiException('x').isNotFound, isFalse);
    });

    test('isRateLimited only for 429', () {
      expect(const ApiException('x', statusCode: 429).isRateLimited, isTrue);
      expect(const ApiException('x', statusCode: 400).isRateLimited, isFalse);
      expect(const ApiException('x').isRateLimited, isFalse);
    });

    test('isServerError for 5xx codes', () {
      expect(const ApiException('x', statusCode: 500).isServerError, isTrue);
      expect(const ApiException('x', statusCode: 599).isServerError, isTrue);
      expect(const ApiException('x', statusCode: 499).isServerError, isFalse);
      expect(const ApiException('x').isServerError, isFalse);
    });
  });

  group('ApiException.fromStatusCode', () {
    test('uses known default messages', () {
      expect(
        ApiException.fromStatusCode(401).message,
        'Unauthorized',
      );
      expect(
        ApiException.fromStatusCode(403).message,
        'Forbidden',
      );
      expect(
        ApiException.fromStatusCode(404).message,
        'Not found',
      );
      expect(
        ApiException.fromStatusCode(429).message,
        'Too many requests',
      );
      expect(
        ApiException.fromStatusCode(500).message,
        'Internal server error',
      );
      expect(
        ApiException.fromStatusCode(503).message,
        'Service unavailable',
      );
    });

    test('carries the status code', () {
      final e = ApiException.fromStatusCode(429);
      expect(e.statusCode, 429);
    });

    test('falls back for unknown 4xx and other codes', () {
      expect(ApiException.fromStatusCode(418).message, 'Request failed');
      expect(ApiException.fromStatusCode(200).message, 'Request failed');
    });

    test('generic fallback for large 5xx codes', () {
      expect(ApiException.fromStatusCode(599).message, 'Server error');
    });

    test('explicit message overrides the default', () {
      final e = ApiException.fromStatusCode(401, message: 'token expired');
      expect(e.message, 'token expired');
      expect(e.statusCode, 401);
    });
  });
}
