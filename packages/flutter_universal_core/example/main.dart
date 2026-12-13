import 'package:flutter_universal_core/flutter_universal_core.dart';

void main() {
  // A repository converts transport errors into one Failure contract.
  const failure = Failure(
    source: FailureSource.timeout,
    message: 'The server did not answer in time',
    code: 'api.timeout',
    retryable: true,
  );

  print(failure);
  print('retryable: ${failure.retryable}');

  // Verification records must name the command that produced them.
  final evidence = Evidence.passed(
    check: 'dart analyze',
    command: 'dart analyze',
    outputExcerpt: 'No issues found!',
  );

  print('${evidence.check}: ${evidence.state.name}');

  // A skipped check must state a reason, so "passed" is never faked.
  final skipped = Evidence.skipped(
    check: 'flutter build ios',
    detail: 'No macOS host available',
  );

  print('${skipped.check}: ${skipped.state.name} (${skipped.detail})');
}
