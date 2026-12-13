// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_book_viewer/flutter_book_viewer.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Center(child: child),
    ),
  );
}

Future<void> _swipeNext(WidgetTester tester) async {
  // A plain drag advances exactly one page; a high-velocity fling may skip
  // pages depending on the platform's page-snapping physics.
  await tester.drag(find.byType(PageView), const Offset(-300, 0));
  await tester.pumpAndSettle();
}

void main() {
  const viewerSize = Size(400, 400);

  Widget buildViewer({
    required int pageCount,
    ValueChanged<int>? onPageChanged,
    Axis scrollDirection = Axis.horizontal,
    ScrollPhysics? physics,
    int initialPage = 0,
    PageController? controller,
    bool twoPageSpread = false,
  }) {
    return _wrap(
      SizedBox(
        width: viewerSize.width,
        height: viewerSize.height,
        child: BookFlipViewer(
          pages: List.generate(
            pageCount,
            (i) => Text('$i', textDirection: TextDirection.ltr),
          ),
          onPageChanged: onPageChanged,
          scrollDirection: scrollDirection,
          physics: physics,
          initialPage: initialPage,
          controller: controller,
          twoPageSpread: twoPageSpread,
        ),
      ),
    );
  }

  testWidgets('renders each page', (tester) async {
    await tester.pumpWidget(buildViewer(pageCount: 3));
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);
    expect(find.text('2'), findsNothing);

    await _swipeNext(tester);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsNothing);
  });

  testWidgets('swipe to page 2 triggers onPageChanged with 1', (tester) async {
    final indices = <int>[];
    await tester.pumpWidget(buildViewer(
      pageCount: 3,
      onPageChanged: indices.add,
    ));

    await _swipeNext(tester);

    expect(indices.last, 1);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('initialPage is honored', (tester) async {
    await tester.pumpWidget(buildViewer(pageCount: 4, initialPage: 2));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets(
      'twoPageSpread shows spread 0 as two pages side by side; '
      'onPageChanged reports the first page index after a swipe',
      (tester) async {
    final indices = <int>[];
    await tester.pumpWidget(buildViewer(
      pageCount: 4,
      onPageChanged: indices.add,
      twoPageSpread: true,
    ));

    // Spread 0 shows pages 0 and 1 side by side.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsNothing);

    final firstRect = tester.getRect(find.text('0'));
    final secondRect = tester.getRect(find.text('1'));
    expect(firstRect.right, lessThanOrEqualTo(secondRect.left));

    // Swipe to the next spread; it reports the first page index (2).
    await _swipeNext(tester);

    expect(indices, [2]);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('twoPageSpread with odd page count renders lone trailing page',
      (tester) async {
    await tester.pumpWidget(buildViewer(pageCount: 3, twoPageSpread: true));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await _swipeNext(tester);

    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('vertical scroll direction works', (tester) async {
    await tester.pumpWidget(buildViewer(
      pageCount: 3,
      scrollDirection: Axis.vertical,
    ));
    expect(find.byType(PageView), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('custom physics restrict scrolling when specified',
      (tester) async {
    final indices = <int>[];
    await tester.pumpWidget(buildViewer(
      pageCount: 3,
      physics: const NeverScrollableScrollPhysics(),
      onPageChanged: indices.add,
    ));

    await _swipeNext(tester);

    expect(indices, isEmpty);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('caller-owned controller is respected and not disposed',
      (tester) async {
    final controller = PageController(initialPage: 1);
    addTearDown(controller.dispose);
    await tester.pumpWidget(buildViewer(pageCount: 3, controller: controller));

    expect(find.text('1'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(controller.hasClients, isFalse);
  });

  testWidgets('initialPage is honored with twoPageSpread', (tester) async {
    // Page index 4 belongs to spread 2 (pages 4 and 5).
    await tester.pumpWidget(buildViewer(
      pageCount: 6,
      initialPage: 4,
      twoPageSpread: true,
    ));
    await tester.pumpAndSettle();
    expect(find.text('4'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });
}
