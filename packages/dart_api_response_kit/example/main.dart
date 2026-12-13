import 'package:dart_api_response_kit/dart_api_response_kit.dart';

Future<void> main() async {
  final response = ApiResponse.ok({'status': 'ready'});
  print(response.isOk);

  final retried = await RetryPolicy.run(
    () async => response,
    policy: const RetryPolicy(
      maxAttempts: 3,
      initialDelay: Duration(milliseconds: 100),
    ),
  );
  print(retried.isOk);
}
