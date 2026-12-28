// ignore_for_file: deprecated_member_use
import 'dart:ui' show SemanticsFlag;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_glass_ui/flutter_glass_ui.dart';

Widget _host(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('tap fires onPressed', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      _host(GlassButton(label: 'Tap', onPressed: () => pressed = true)),
    );
    await tester.tap(find.byType(GlassButton));
    expect(pressed, isTrue);
  });

  testWidgets('disabled when onPressed is null', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      _host(
        const GlassButton(
          label: 'Disabled',
          onPressed: null,
        ),
      ),
    );
    // The InkWell must not be tappable when no callback is provided.
    expect(find.byType(InkWell), findsOneWidget);
    final inkWell = tester.widget<InkWell>(find.byType(InkWell));
    expect(inkWell.onTap, isNull);

    // Visibly dimmed Material background and border for disabled state.
    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(GlassButton),
        matching: find.byType(Material),
      ),
    );
    expect(material.color?.a, lessThan(0.10));

    final handle = tester.ensureSemantics();
    final semantics = tester.getSemantics(find.byType(GlassButton));
    expect(semantics.hasFlag(SemanticsFlag.isButton), isTrue);
    expect(semantics.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
    expect(semantics.hasFlag(SemanticsFlag.isEnabled), isFalse);
    handle.dispose();

    // Tapping must not invoke any callback.
    await tester.tap(find.byType(GlassButton), warnIfMissed: false);
    expect(pressed, isFalse);
  });

  testWidgets('semantics label is applied', (tester) async {
    await tester.pumpWidget(
      _host(
        GlassButton(
          label: 'Save',
          onPressed: () {},
          semanticsLabel: 'Save document',
        ),
      ),
    );
    final handle = tester.ensureSemantics();
    final semantics = tester.getSemantics(find.byType(GlassButton));
    expect(semantics.label, 'Save document');
    expect(semantics.hasFlag(SemanticsFlag.isButton), isTrue);
    handle.dispose();
  });

  testWidgets('tooltip is shown on long press', (tester) async {
    await tester.pumpWidget(
      _host(GlassButton(
          label: 'Save', onPressed: () {}, tooltip: 'Saves the file')),
    );
    await tester.longPress(find.byType(GlassButton));
    await tester.pump();
    expect(find.text('Saves the file'), findsOneWidget);
  });

  testWidgets('renders label', (tester) async {
    await tester
        .pumpWidget(_host(GlassButton(label: 'Hello', onPressed: () {})));
    expect(find.text('Hello'), findsOneWidget);
  });
}
