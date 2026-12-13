import 'package:test/test.dart';

import 'package:dart_core_toolkit/dart_core_toolkit.dart';

void main() {
  group('AppException base', () {
    test('stores message and optional code', () {
      const withoutCode = AppException('plain');
      expect(withoutCode.message, 'plain');
      expect(withoutCode.code, isNull);

      const withCode = AppException('detailed', code: 'E42');
      expect(withCode.message, 'detailed');
      expect(withCode.code, 'E42');
    });

    test('toString includes code when present', () {
      expect(const AppException('plain').toString(), 'AppException: plain');
      expect(
        const AppException('detailed', code: 'E42').toString(),
        'AppException(E42): detailed',
      );
    });

    test('is an Exception', () {
      expect(const AppException('x'), isException);
    });
  });

  group('NetworkException', () {
    test('stores message, code and statusCode', () {
      const e = NetworkException('timeout', code: 'NET', statusCode: 504);
      expect(e.message, 'timeout');
      expect(e.code, 'NET');
      expect(e.statusCode, 504);
    });

    test('statusCode is optional', () {
      const e = NetworkException('offline');
      expect(e.statusCode, isNull);
      expect(e.code, isNull);
    });

    test('toString includes status and code', () {
      expect(
        const NetworkException('timeout', code: 'NET', statusCode: 504)
            .toString(),
        'NetworkException(NET) [504]: timeout',
      );
      expect(
        const NetworkException('offline').toString(),
        'NetworkException: offline',
      );
    });

    test('is an AppException', () {
      expect(const NetworkException('x'), isA<AppException>());
    });
  });

  group('ValidationException', () {
    test('stores field, message and optional code', () {
      const e =
          ValidationException(field: 'email', message: 'invalid', code: 'V1');
      expect(e.field, 'email');
      expect(e.message, 'invalid');
      expect(e.code, 'V1');
    });

    test('toString includes field', () {
      expect(
        const ValidationException(field: 'email', message: 'invalid')
            .toString(),
        'ValidationException(email): invalid',
      );
      expect(
        const ValidationException(
                field: 'email', message: 'invalid', code: 'V1')
            .toString(),
        'ValidationException(V1, email): invalid',
      );
    });

    test('is an AppException', () {
      expect(
        const ValidationException(field: 'a', message: 'b'),
        isA<AppException>(),
      );
    });
  });

  group('StorageException', () {
    test('stores message and optional code', () {
      const e = StorageException('disk full', code: 'S1');
      expect(e.message, 'disk full');
      expect(e.code, 'S1');
    });

    test('toString matches base behavior', () {
      expect(
        const StorageException('disk full', code: 'S1').toString(),
        'AppException(S1): disk full',
      );
    });

    test('is an AppException', () {
      expect(const StorageException('x'), isA<AppException>());
    });
  });

  group('catchability', () {
    test('subclasses can be caught as AppException', () {
      AppException? caught;
      try {
        throw const NetworkException('no route');
      } on AppException catch (e) {
        caught = e;
      }
      expect(caught, isA<NetworkException>());
      expect(caught.message, 'no route');
    });
  });
}
