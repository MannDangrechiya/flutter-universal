import 'package:ecosystem_showcase/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_universal_testing/flutter_universal_testing.dart';

void main() {
  for (final c in ViewportCase.fuResponsiveMatrix) {
    testWidgets('EcosystemShowcaseApp fits ${c.name}', (tester) async {
      await pumpViewportCase(
        tester,
        c,
        (_) => const EcosystemShowcaseApp(),
      );
      expect(find.text('Flutter Universal Ecosystem'), findsOneWidget);
    });
  }
}
