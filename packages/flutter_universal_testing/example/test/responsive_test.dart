// ignore_for_file: deprecated_member_use
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_universal_testing/flutter_universal_testing.dart';
import 'package:flutter_universal_testing_example/main.dart';

void main() {
  // One testWidgets per case, so a failure names the exact screen.
  for (final viewportCase in ViewportCase.fuResponsiveMatrix) {
    testWidgets('SignInCard fits ${viewportCase.name}', (tester) async {
      await pumpViewportCase(tester, viewportCase, (_) => const SignInCard());

      expect(find.text('Welcome back'), findsOneWidget);
      await expectActionReachable(tester, find.text('Sign in'));
    });
  }
}
