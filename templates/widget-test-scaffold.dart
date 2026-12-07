// Template: responsive widget test scaffold using flutter_universal_testing.
// Copy into <project>/test/<feature>_responsive_test.dart and adapt.
// Verified with: Flutter 3.47.2 stable (see docs/audits).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Path dependency — adjust to your workspace, e.g. via pubspec:
//   flutter_universal_testing:
//     path: ../flutter-universal/packages/flutter_universal_testing
import 'package:flutter_universal_testing/flutter_universal_testing.dart';

void main() {
  // The FU-UI-001 minimum matrix; extend with project-specific cases
  // (RTL locales, your actual keyboard inset, golden cases).
  for (final c in ViewportCase.fuResponsiveMatrix) {
    testWidgets('myScreen adapts to ${c.name}', (tester) async {
      await pumpViewportCase(tester, c, (context) => const MyScreen());
      // Assert behavior, not existence:
      expect(find.byType(MyScreen), findsOneWidget);
    });
  }
}

class MyScreen extends StatelessWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(body: Placeholder());
}
