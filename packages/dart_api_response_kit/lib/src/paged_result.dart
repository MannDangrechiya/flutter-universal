/// Represents a paginated list of items from an API.
class PagedResult<T> {
  /// Creates a [PagedResult].
  const PagedResult({
    required this.items,
    required this.page,
    required this.totalPages,
  });

  /// Items in the current page.
  final List<T> items;

  /// Current 1-based page index.
  final int page;

  /// Total number of available pages.
  final int totalPages;

  /// Returns `true` if more pages are available.
  bool get hasNextPage => page < totalPages;

  /// Returns `true` if an earlier page exists.
  bool get hasPreviousPage => page > 1;

  /// The next page index, or `null` when on the last page.
  int? get nextPage => hasNextPage ? page + 1 : null;

  /// The previous page index, or `null` when on the first page.
  int? get previousPage => hasPreviousPage ? page - 1 : null;

  /// Returns a new [PagedResult] with every item transformed by [transform].
  PagedResult<R> map<R>(R Function(T item) transform) => PagedResult<R>(
        items: items.map(transform).toList(),
        page: page,
        totalPages: totalPages,
      );

  /// Returns a copy of this page with the given fields replaced.
  PagedResult<T> copyWith({
    List<T>? items,
    int? page,
    int? totalPages,
  }) =>
      PagedResult<T>(
        items: items ?? this.items,
        page: page ?? this.page,
        totalPages: totalPages ?? this.totalPages,
      );

  /// Creates an empty single-page [PagedResult].
  static PagedResult<T> empty<T>({int page = 1, int totalPages = 1}) =>
      PagedResult<T>(items: const [], page: page, totalPages: totalPages);

  /// Builds a [PagedResult] from a total item [count], computing
  /// [totalPages] as `ceil(totalCount / pageSize)` with a minimum of 1.
  static PagedResult<T> fromCount<T>({
    required List<T> items,
    required int page,
    required int pageSize,
    required int totalCount,
  }) {
    assert(pageSize > 0, 'pageSize must be greater than zero');
    final int totalPages = (totalCount / pageSize).ceil();
    return PagedResult<T>(
      items: items,
      page: page,
      totalPages: totalPages < 1 ? 1 : totalPages,
    );
  }

  @override
  String toString() => 'PagedResult(items: ${items.length}, page: $page, '
      'totalPages: $totalPages)';
}
