// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_glass_ui/flutter_glass_ui.dart';

void main() {
  Finder scaleFinder() => find.descendant(
        of: find.byType(PressableScale),
        matching: find.byType(AnimatedScale),
      );

  testWidgets('scale animates down on press down and back on up',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PressableScale(onTap: () {}, child: const Text('Press me')),
          ),
        ),
      ),
    );

    final gesture =
        await tester.startGesture(tester.getCenter(find.text('Press me')));
    await tester.pump(const Duration(milliseconds: 40));
    var scale = tester.widget<AnimatedScale>(scaleFinder()).scale;
    expect(scale, 0.96);

    // Animation continues toward the pressed target.
    await tester.pumpAndSettle();
    scale = tester.widget<AnimatedScale>(scaleFinder()).scale;
    expect(scale, 0.96);

    await gesture.up();
    await tester.pumpAndSettle();
    scale = tester.widget<AnimatedScale>(scaleFinder()).scale;
    expect(scale, 1.0);
  });

  testWidgets('onTap fires on release', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PressableScale(
                onTap: () => tapped = true, child: const Text('Press me')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Press me'));
    expect(tapped, isTrue);
  });

  testWidgets('scale returns to 1.0 on tap cancel', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PressableScale(child: const Text('Press me')),
          ),
        ),
      ),
    );
    final gesture =
        await tester.startGesture(tester.getCenter(find.text('Press me')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(scaleFinder()).scale,
      0.96,
    );
    await gesture.moveTo(const Offset(2000, 0));
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(scaleFinder()).scale,
      1.0,
    );
  });
}
