import 'package:dart_api_response_kit/dart_api_response_kit.dart';

Future<void> main() async {
  const ok = ApiResponse.ok({'status': 'ready'});
  print('OK: ${ok.isOk}');

  final notFound = ApiException.fromStatusCode(404);
  print('Not found: ${notFound.isNotFound} (${notFound.message})');

  final page = PagedResult.fromCount(
    items: const ['item1', 'item2'],
    page: 1,
    pageSize: 2,
    totalCount: 5,
  );
  print('Page ${page.page}/${page.totalPages}, next=${page.nextPage}');

  final retried = await RetryPolicy.run(
    () async => ok,
    policy: const RetryPolicy(
      maxAttempts: 3,
      initialDelay: Duration(milliseconds: 50),
      jitter: true,
    ),
  );
  print('Retried ok: ${retried.isOk}');
}
