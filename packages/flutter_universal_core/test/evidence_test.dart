import 'package:test/test.dart';

import 'package:flutter_universal_core/flutter_universal_core.dart';

void main() {
  group('Evidence', () {
    test('passed requires a command; renders both', () {
      final e = Evidence.passed(
        check: 'dart analyze',
        command: 'dart analyze',
        outputExcerpt: 'No issues found!',
      );
      expect(e.state, VerificationState.passed);
      final text = e.toString();
      expect(text, contains('dart analyze'));
      expect(text, contains('No issues found!'));
    });

    test('skipped without a reason is a compile-time-plus-runtime error', () {
      expect(
        () => Evidence(check: 'x', state: VerificationState.skipped),
        throwsA(isA<AssertionError>()),
      );
    });

    test('skipped with reason records the reason', () {
      final e = Evidence.skipped(
        check: 'flutter build ios',
        detail: 'iOS toolchain unavailable on Windows host',
      );
      expect(e.state, VerificationState.skipped);
      expect(e.toString(), contains('iOS toolchain unavailable'));
    });

    test('notApplicable requires detail', () {
      expect(
        () => Evidence(check: 'x', state: VerificationState.notApplicable),
        throwsA(isA<AssertionError>()),
      );
      final e = Evidence.notApplicable(
        check: 'flutter analyze',
        detail: 'no Dart code in scope',
      );
      expect(e.detail, isNotNull);
    });

    test('failed records exact command for reproduction', () {
      const e = Evidence(
        check: 'dart test',
        state: VerificationState.failed,
        command: 'dart test test/x.dart',
        outputExcerpt: '1 failing',
      );
      expect(e.state, VerificationState.failed);
      expect(e.command, 'dart test test/x.dart');
    });
  });
}
