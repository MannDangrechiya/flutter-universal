import 'package:dart_api_response_kit/dart_api_response_kit.dart';
import 'package:test/test.dart';

void main() {
  group('PagedResult basics', () {
    test('holds items, page and totalPages', () {
      const result = PagedResult<int>(
        items: [1, 2],
        page: 2,
        totalPages: 5,
      );
      expect(result.items, [1, 2]);
      expect(result.page, 2);
      expect(result.totalPages, 5);
    });

    test('hasNextPage', () {
      const last = PagedResult<int>(items: [], page: 3, totalPages: 3);
      const middle = PagedResult<int>(items: [], page: 1, totalPages: 3);
      expect(last.hasNextPage, isFalse);
      expect(middle.hasNextPage, isTrue);
    });
  });

  group('PagedResult pagination getters', () {
    test('hasPreviousPage is true only after page 1', () {
      const first = PagedResult<int>(items: [], page: 1, totalPages: 3);
      const second = PagedResult<int>(items: [], page: 2, totalPages: 3);
      expect(first.hasPreviousPage, isFalse);
      expect(second.hasPreviousPage, isTrue);
    });

    test('nextPage returns page+1 or null on last page', () {
      const first = PagedResult<int>(items: [], page: 1, totalPages: 3);
      const last = PagedResult<int>(items: [], page: 3, totalPages: 3);
      expect(first.nextPage, 2);
      expect(last.nextPage, isNull);
    });

    test('previousPage returns page-1 or null on first page', () {
      const first = PagedResult<int>(items: [], page: 1, totalPages: 3);
      const third = PagedResult<int>(items: [], page: 3, totalPages: 3);
      expect(first.previousPage, isNull);
      expect(third.previousPage, 2);
    });
  });

  group('PagedResult.map', () {
    test('transforms items preserving page metadata', () {
      const result = PagedResult<String>(
        items: ['a', 'bb'],
        page: 2,
        totalPages: 4,
      );
      final lengths = result.map((s) => s.length);
      expect(lengths.items, [1, 2]);
      expect(lengths.page, 2);
      expect(lengths.totalPages, 4);
      expect(lengths, isA<PagedResult<int>>());
    });

    test('map on empty page yields empty result', () {
      const result = PagedResult<int>(items: <int>[], page: 1, totalPages: 1);
      expect(result.map((i) => i * 2).items, isEmpty);
    });
  });

  group('PagedResult.copyWith', () {
    test('replaces provided fields', () {
      const result = PagedResult<int>(items: [1], page: 1, totalPages: 2);
      final copy = result.copyWith(page: 2, items: [9, 8]);
      expect(copy.items, [9, 8]);
      expect(copy.page, 2);
      expect(copy.totalPages, 2);
    });

    test('keeps fields when arguments are omitted', () {
      const result = PagedResult<int>(items: [1], page: 1, totalPages: 2);
      final copy = result.copyWith();
      expect(copy.items, [1]);
      expect(copy.page, 1);
      expect(copy.totalPages, 2);
    });
  });

  group('PagedResult.empty', () {
    test('creates an empty single-page result by default', () {
      final result = PagedResult.empty<String>();
      expect(result.items, isEmpty);
      expect(result.page, 1);
      expect(result.totalPages, 1);
    });

    test('accepts custom page and totalPages', () {
      final result = PagedResult.empty<String>(page: 3, totalPages: 7);
      expect(result.page, 3);
      expect(result.totalPages, 7);
    });
  });

  group('PagedResult.fromCount', () {
    test('computes totalPages with ceil', () {
      final result = PagedResult.fromCount<int>(
        items: [1, 2, 3],
        page: 1,
        pageSize: 2,
        totalCount: 5,
      );
      expect(result.totalPages, 3);
      expect(result.items, [1, 2, 3]);
      expect(result.page, 1);
    });

    test('exact division needs no rounding', () {
      final result = PagedResult.fromCount<int>(
        items: [1],
        page: 2,
        pageSize: 10,
        totalCount: 20,
      );
      expect(result.totalPages, 2);
    });

    test('zero total count yields at least one page', () {
      final result = PagedResult.fromCount<String>(
        items: const [],
        page: 1,
        pageSize: 10,
        totalCount: 0,
      );
      expect(result.totalPages, 1);
      expect(result.items, isEmpty);
    });

    test('large total count rounds up correctly', () {
      final result = PagedResult.fromCount<String>(
        items: const [],
        page: 1,
        pageSize: 3,
        totalCount: 100,
      );
      expect(result.totalPages, 34);
    });
  });
}
