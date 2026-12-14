import 'package:adaptive_form/adaptive_form.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_universal_testing/flutter_universal_testing.dart';

/// Demonstrates the FU-UI-001 verification matrix driven by the
/// flutter_universal_testing harness against the example form.
void main() {
  for (final c in ViewportCase.fuResponsiveMatrix) {
    testWidgets('adaptive form adapts to ${c.name}', (tester) async {
      await pumpViewportCase(tester, c, (context) => const AdaptiveLoginForm());
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      await expectActionReachable(tester, find.text('Submit'));
    });
  }
}
