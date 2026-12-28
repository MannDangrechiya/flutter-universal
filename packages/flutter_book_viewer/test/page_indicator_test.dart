// ignore_for_file: deprecated_member_use
import 'dart:ui' show SemanticsFlag;

import 'package:flutter/material.dart';
import 'package:flutter_book_viewer/flutter_book_viewer.dart';
import 'package:flutter_test/flutter_test.dart';

Key _dotKey(int index) => ValueKey('page_indicator_dot_$index');

void main() {
  Widget buildIndicator({
    required int count,
    required int activeIndex,
    ValueChanged<int>? onTap,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: PageIndicator(
            count: count,
            activeIndex: activeIndex,
            onTap: onTap,
          ),
        ),
      ),
    );
  }

  testWidgets('renders one dot per page with the active dot highlighted',
      (tester) async {
    await tester.pumpWidget(buildIndicator(count: 4, activeIndex: 1));

    expect(find.byType(PageIndicator), findsOneWidget);
    final containers = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(PageIndicator),
            matching: find.byType(Container),
          ),
        )
        .toList();
    expect(containers, hasLength(4));

    // Active dot is opaque; inactive dots are faded.
    expect(containers[1].decoration, isA<BoxDecoration>());
    final activeDecoration = containers[1].decoration! as BoxDecoration;
    final inactiveDecoration = containers[0].decoration! as BoxDecoration;
    expect(activeDecoration.color, Colors.black);
    expect(inactiveDecoration.color, Colors.black26);
    expect(activeDecoration.shape, BoxShape.rectangle);
    expect(activeDecoration.borderRadius, isNotNull);

    // The active dot is scaled up (1.25x base dot size).
    final activeSize = tester.getSize(find.byKey(_dotKey(1)));
    final inactiveSize = tester.getSize(find.byKey(_dotKey(0)));
    expect(activeSize.width, closeTo(10, 0.01));
    expect(activeSize.height, closeTo(8, 0.01));
    expect(inactiveSize.width, closeTo(8, 0.01));
    expect(inactiveSize.height, closeTo(8, 0.01));
  });

  testWidgets(
      'onTap reports the tapped index and meets 48x48 target + semantics',
      (tester) async {
    final tapped = <int>[];
    await tester.pumpWidget(buildIndicator(
      count: 5,
      activeIndex: 0,
      onTap: tapped.add,
    ));

    final handle = tester.ensureSemantics();
    final detectors = find.byType(GestureDetector);
    expect(detectors, findsNWidgets(5));
    final targetSize = tester.getSize(detectors.at(2));
    expect(targetSize.width, greaterThanOrEqualTo(48));
    expect(targetSize.height, greaterThanOrEqualTo(48));

    final semantics = tester.getSemantics(detectors.at(2));
    expect(semantics.label, 'Page 3 of 5');
    expect(semantics.hasFlag(SemanticsFlag.isButton), isTrue);
    handle.dispose();

    await tester.tap(find.byKey(_dotKey(2)));
    await tester.pump();

    expect(tapped, [2]);
  });

  testWidgets('without onTap the dots are not interactive', (tester) async {
    await tester.pumpWidget(buildIndicator(count: 3, activeIndex: 0));
    expect(find.byType(GestureDetector), findsNothing);
  });

  testWidgets('many dots wrap without overflow in a narrow surface',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(200, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              child: PageIndicator(count: 30, activeIndex: 5),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    // Wrap creates multiple rows of dots inside the narrow surface.
    final wrapRect = tester.getRect(find.byType(Wrap));
    expect(wrapRect.height, greaterThan(8));
  });

  test('asserts invalid activeIndex', () {
    expect(
      () => PageIndicator(count: 3, activeIndex: 3),
      throwsAssertionError,
    );
    expect(
      () => PageIndicator(count: 3, activeIndex: -1),
      throwsAssertionError,
    );
  });
}
