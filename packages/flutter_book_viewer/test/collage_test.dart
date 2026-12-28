// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_book_viewer/flutter_book_viewer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CollageSlot', () {
    test('right/bottom getters compute edges', () {
      final slot = CollageSlot(left: 0.1, top: 0.2, width: 0.3, height: 0.4);
      expect(slot.right, closeTo(0.4, 1e-9));
      expect(slot.bottom, closeTo(0.6, 1e-9));
    });

    test('copyWith replaces only provided fields', () {
      final slot = CollageSlot(left: 0.1, top: 0.2, width: 0.3, height: 0.4);
      final copy = slot.copyWith(width: 0.5);
      expect(copy.left, 0.1);
      expect(copy.top, 0.2);
      expect(copy.width, 0.5);
      expect(copy.height, 0.4);

      final identicalCopy = slot.copyWith();
      expect(identicalCopy, slot);
    });

    test('accepts slots within tolerance of the unit square', () {
      expect(
        () => CollageSlot(left: 0, top: 0, width: 1.0001, height: 1),
        returnsNormally,
      );
      expect(
        () => CollageSlot(left: 0, top: 0, width: 1.001, height: 1),
        throwsArgumentError,
      );
    });

    test('rejects negative values', () {
      expect(
        () => CollageSlot(left: -0.01, top: 0, width: 1, height: 1),
        throwsArgumentError,
      );
      expect(
        () => CollageSlot(left: 0, top: -0.01, width: 1, height: 1),
        throwsArgumentError,
      );
      expect(
        () => CollageSlot(left: 0, top: 0, width: -0.01, height: 1),
        throwsArgumentError,
      );
      expect(
        () => CollageSlot(left: 0, top: 0, width: 1, height: -0.01),
        throwsArgumentError,
      );
    });
  });

  group('CollageTemplates', () {
    const templates = {
      'twoUp': CollageTemplates.twoUp,
      'threeUp': CollageTemplates.threeUp,
      'quad': CollageTemplates.quad,
      'hero': CollageTemplates.hero,
    };

    test('all templates produce the expected slot counts', () {
      expect(CollageTemplates.twoUp(), hasLength(2));
      expect(CollageTemplates.threeUp(), hasLength(3));
      expect(CollageTemplates.quad(), hasLength(4));
      expect(CollageTemplates.hero(), hasLength(3));
    });

    test('all templates are within bounds and tile the unit square', () {
      for (final entry in templates.entries) {
        final slots = entry.value();
        for (final slot in slots) {
          expect(slot.left, greaterThanOrEqualTo(0),
              reason: '${entry.key}: $slot');
          expect(slot.top, greaterThanOrEqualTo(0),
              reason: '${entry.key}: $slot');
          expect(slot.right, lessThanOrEqualTo(1.0001),
              reason: '${entry.key}: $slot');
          expect(slot.bottom, lessThanOrEqualTo(1.0001),
              reason: '${entry.key}: $slot');
        }
        // Template fills the corners of the page.
        final coversTopLeft = slots.any((s) => s.left <= 0.01 && s.top <= 0.01);
        final coversBottomRight = slots.any(
          (s) => s.right >= 0.99 && s.bottom >= 0.99,
        );
        expect(coversTopLeft, isTrue, reason: entry.key);
        expect(coversBottomRight, isTrue, reason: entry.key);
      }
    });

    test('hero has a big top tile around 60% height', () {
      final slots = CollageTemplates.hero();
      final heroSlot = slots.first;
      expect(heroSlot.width, 1);
      expect(heroSlot.height, greaterThan(0.5));
      expect(heroSlot.height, lessThan(0.7));

      // The two bottom tiles sit below the hero.
      for (final slot in slots.skip(1)) {
        expect(slot.top, greaterThanOrEqualTo(heroSlot.height));
      }
    });
  });

  group('CollageGrid', () {
    Widget buildGrid({
      required List<CollageSlot> slots,
      int? childCount,
      double aspectRatio = 1.0,
      EdgeInsetsGeometry? padding,
    }) {
      final count = childCount ?? slots.length;
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 400,
              child: CollageGrid(
                slots: slots,
                aspectRatio: aspectRatio,
                padding: padding,
                children: List.generate(
                  count,
                  (i) => Container(key: ValueKey('child-$i')),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('positions children proportionally to their slots',
        (tester) async {
      final slots = [
        CollageSlot(left: 0, top: 0, width: 0.5, height: 0.5),
        CollageSlot(left: 0.5, top: 0, width: 0.5, height: 0.5),
        CollageSlot(left: 0, top: 0.5, width: 0.5, height: 0.5),
        CollageSlot(left: 0.5, top: 0.5, width: 0.5, height: 0.5),
      ];
      await tester.pumpWidget(buildGrid(slots: slots));

      // Rect coordinates are global, so compare each child against the
      // grid's own origin. The grid surface is 400x400 in the SizedBox.
      final origin = tester.getRect(find.byType(CollageGrid)).topLeft;

      final topLeft = tester.getRect(find.byKey(const ValueKey('child-0')));
      expect(topLeft.topLeft - origin, Offset.zero);
      expect(topLeft.size, const Size(200, 200));

      final topRight = tester.getRect(find.byKey(const ValueKey('child-1')));
      expect(topRight.topLeft - origin, const Offset(200, 0));
      expect(topRight.size, const Size(200, 200));

      final bottomLeft = tester.getRect(find.byKey(const ValueKey('child-2')));
      expect(bottomLeft.topLeft - origin, const Offset(0, 200));
      expect(bottomLeft.size, const Size(200, 200));

      final bottomRight = tester.getRect(find.byKey(const ValueKey('child-3')));
      expect(bottomRight.topLeft - origin, const Offset(200, 200));
      expect(bottomRight.size, const Size(200, 200));
    });

    testWidgets('honors aspectRatio when constraints are loose',
        (tester) async {
      final slots = [CollageSlot(left: 0, top: 0, width: 1, height: 1)];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 400,
                child: CollageGrid(
                  slots: slots,
                  aspectRatio: 2.0,
                  children: [Container(key: const ValueKey('child-0'))],
                ),
              ),
            ),
          ),
        ),
      );

      final gridRect = tester.getRect(find.byType(CollageGrid));
      expect(gridRect.size, const Size(400, 200));
    });

    testWidgets('throws ArgumentError when slots/children counts mismatch',
        (tester) async {
      expect(
        () => buildGrid(
          slots: CollageTemplates.twoUp(),
          childCount: 3,
        ),
        throwsArgumentError,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('throws ArgumentError for an out-of-bounds slot',
        (tester) async {
      expect(
        () => buildGrid(
          slots: [
            CollageSlot(left: 0, top: 0, width: 1, height: 1),
            CollageSlot(left: 0.5, top: 0, width: 1, height: 1),
          ],
        ),
        throwsArgumentError,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('fiveUp and sixUp templates render cleanly inside CollageGrid',
        (tester) async {
      final five = CollageTemplates.fiveUp();
      final six = CollageTemplates.sixUp();
      expect(five, hasLength(5));
      expect(six, hasLength(6));

      await tester.pumpWidget(buildGrid(slots: five));
      expect(find.byKey(const ValueKey('child-4')), findsOneWidget);

      await tester.pumpWidget(buildGrid(slots: six));
      expect(find.byKey(const ValueKey('child-5')), findsOneWidget);
    });
  });
}
