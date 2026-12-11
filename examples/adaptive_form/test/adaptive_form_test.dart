import 'package:adaptive_form/adaptive_form.dart';
// Preserves Flutter <3.47 compatibility (sdk: >=3.6.0 <4.0.0).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(Widget child) => MaterialApp(
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('wide layout (840+) renders row with reset', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(const AdaptiveLoginForm()));
    await tester.pump();
    expect(find.byType(Row), findsOneWidget);
  });

  testWidgets('narrow layout renders column with reset button', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(const AdaptiveLoginForm()));
    await tester.pump();
    expect(find.byType(Row), findsNothing);
    expect(find.text('Reset'), findsWidgets);
  });

  testWidgets('invalid input blocks submit and shows errors', (tester) async {
    await tester.pumpWidget(wrap(const AdaptiveLoginForm()));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(find.text('required'), findsNWidgets(1));
    expect(find.text('min 4 chars'), findsNWidgets(1));
  });

  testWidgets('valid input allows simulated submit', (tester) async {
    await tester.pumpWidget(wrap(const AdaptiveLoginForm()));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).at(0), 'ada');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(find.text('Submit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Submitted (simulated).'), findsOneWidget);
  });
}
