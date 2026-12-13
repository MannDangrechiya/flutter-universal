import 'package:dart_api_response_kit/dart_api_response_kit.dart';
import 'package:test/test.dart';

void main() {
  group('ApiResponse basics', () {
    test('ok() creates a 200 response with data', () {
      final response = ApiResponse.ok('payload');
      expect(response.statusCode, 200);
      expect(response.data, 'payload');
      expect(response.message, isNull);
      expect(response.isOk, isTrue);
    });

    test('isOk is true for all 2xx codes', () {
      for (final code in [200, 201, 204, 299]) {
        expect(ApiResponse<int>(statusCode: code).isOk, isTrue,
            reason: '$code');
      }
    });

    test('isOk is false outside 2xx', () {
      for (final code in [199, 300, 404, 500]) {
        expect(
          ApiResponse<int>(statusCode: code).isOk,
          isFalse,
          reason: '$code',
        );
      }
    });
  });

  group('ApiResponse status helpers', () {
    test('isClientError is true only for 4xx', () {
      expect(ApiResponse<int>(statusCode: 400).isClientError, isTrue);
      expect(ApiResponse<int>(statusCode: 499).isClientError, isTrue);
      expect(ApiResponse<int>(statusCode: 399).isClientError, isFalse);
      expect(ApiResponse<int>(statusCode: 500).isClientError, isFalse);
    });

    test('isServerError is true only for 5xx', () {
      expect(ApiResponse<int>(statusCode: 500).isServerError, isTrue);
      expect(ApiResponse<int>(statusCode: 599).isServerError, isTrue);
      expect(ApiResponse<int>(statusCode: 499).isServerError, isFalse);
      expect(ApiResponse<int>(statusCode: 600).isServerError, isFalse);
    });

    test('isRateLimited is true only for 429', () {
      expect(ApiResponse<int>(statusCode: 429).isRateLimited, isTrue);
      expect(ApiResponse<int>(statusCode: 428).isRateLimited, isFalse);
      expect(ApiResponse<int>(statusCode: 430).isRateLimited, isFalse);
    });
  });

  group('ApiResponse.copyWith', () {
    test('replaces provided fields', () {
      const response = ApiResponse<String>(
        statusCode: 500,
        message: 'boom',
      );
      final updated = response.copyWith(statusCode: 200, data: 'hi');
      expect(updated.statusCode, 200);
      expect(updated.data, 'hi');
      expect(updated.message, 'boom');
    });

    test('keeps fields when arguments are omitted', () {
      final response = ApiResponse<int>(statusCode: 201, data: 7);
      final copy = response.copyWith();
      expect(copy.statusCode, 201);
      expect(copy.data, 7);
      expect(copy.message, isNull);
      expect(identical(copy, response), isFalse);
    });
  });

  group('ApiResponse.dataOrThrow', () {
    test('returns data when present', () {
      expect(ApiResponse.ok('x').dataOrThrow(), 'x');
    });

    test('throws with response message when data is null', () {
      const response = ApiResponse<int>(statusCode: 404, message: 'missing');
      expect(
        response.dataOrThrow,
        throwsA(
          isA<ApiException>()
              .having((e) => e.message, 'message', 'missing')
              .having((e) => e.statusCode, 'statusCode', 404),
        ),
      );
    });

    test('throws with default message when message is null', () {
      const response = ApiResponse<int>(statusCode: 500);
      expect(
        response.dataOrThrow,
        throwsA(
          isA<ApiException>()
              .having((e) => e.message, 'message', 'No data')
              .having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });
  });

  group('ApiResponse.when', () {
    test('calls ok for 2xx', () {
      final result = ApiResponse.ok('good').when(
        ok: (r) => 'ok:${r.data}',
        error: (r) => 'err:${r.statusCode}',
      );
      expect(result, 'ok:good');
    });

    test('calls error for non-2xx', () {
      final result = const ApiResponse<String>(statusCode: 503).when(
        ok: (r) => 'ok:${r.data}',
        error: (r) => 'err:${r.statusCode}',
      );
      expect(result, 'err:503');
    });
  });
}
