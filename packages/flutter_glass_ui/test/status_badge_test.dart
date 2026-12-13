// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_glass_ui/flutter_glass_ui.dart';

void main() {
  testWidgets('renders label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: StatusBadge(label: 'Active'))),
    );
    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets('exposes semantics label when provided', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
            body:
                StatusBadge(label: 'Active', semanticsLabel: 'Status: active')),
      ),
    );
    final handle = tester.ensureSemantics();
    final semantics = tester.getSemantics(find.byType(StatusBadge));
    expect(semantics.label, 'Status: active');
    handle.dispose();
  });

  testWidgets('no overflow at 2x text scale in a 300px surface',
      (tester) async {
    tester.view.physicalSize = const Size(300, 300);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaleFactor: 2.0),
          child: Scaffold(
            body: Center(child: StatusBadge(label: 'Synchronizing data')),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(StatusBadge), findsOneWidget);
  });

  testWidgets('long label ellipsizes at maxLines instead of overflowing',
      (tester) async {
    tester.view.physicalSize = const Size(300, 300);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaleFactor: 2.0),
          child: Scaffold(
            body: Center(
              child: StatusBadge(
                  label: 'A very long status label for overflow testing'),
            ),
          ),
        ),
      ),
    );

    final text = tester.widget<Text>(find.byType(Text));
    expect(text.maxLines, 2);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });

  testWidgets('badge width tracks content (mainAxisSize behavior)',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: StatusBadge(label: 'OK')),
        ),
      ),
    );
    final badge = tester.getRect(find.byWidgetPredicate((w) => w is Container));
    expect(badge.width, lessThan(100));
  });
}
