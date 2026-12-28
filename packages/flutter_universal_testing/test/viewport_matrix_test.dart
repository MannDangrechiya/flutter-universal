// Preserves Flutter <3.47 compatibility (sdk: >=3.6.0 <4.0.0).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_universal_testing/flutter_universal_testing.dart';

/// A well-behaved form: constrained, scrollable, keyboard-aware.
Widget goodLayout() => Scaffold(
      bottomNavigationBar: const SizedBox(height: 48),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 600;
              return Column(
                children: [
                  const TextField(
                    decoration: InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  const TextField(
                    decoration: InputDecoration(labelText: 'Password'),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: compact ? double.infinity : 320,
                    child: const FilledButton(
                      onPressed: null,
                      child: Text('Sign in'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

/// A deliberately broken layout: fixed 400-px Row header inside 320 width.
Widget badLayout() => const Scaffold(
      body: Row(
        children: [
          SizedBox(width: 400, child: Text('fixed header')),
        ],
      ),
    );

void main() {
  group('pumpViewportCase — the FU-UI-001 matrix', () {
    for (final c in ViewportCase.fuResponsiveMatrix) {
      testWidgets('good layout survives ${c.name}', (tester) async {
        await pumpViewportCase(tester, c, (context) => goodLayout());
        expect(find.byType(TextField), findsNWidgets(2));
      });
    }

    testWidgets('keyboard case actually simulates a keyboard inset',
        (tester) async {
      final c = ViewportCase.fuResponsiveMatrix[1];
      await pumpViewportCase(tester, c, (context) => goodLayout(),
          exercise: (context) async {
        expect(
          MediaQuery.viewInsetsOf(context).bottom,
          greaterThan(0),
          reason: 'keyboard simulation must reach the widget tree',
        );
      });
    });

    testWidgets('text scale larger than 1 is applied', (tester) async {
      final c = ViewportCase.fuResponsiveMatrix[4]; // 1.8x
      await pumpViewportCase(
        tester,
        c,
        (context) => const Scaffold(body: Text('Sign in')),
      );
      final text = tester.renderObject<RenderBox>(find.text('Sign in'));
      expect(text.size.height, greaterThan(14));
    });
  });

  group('pumpViewportCase — exception capture', () {
    testWidgets('a overflowing layout fails with the case label',
        (tester) async {
      // 320x568 with a 400-px fixed child must overflow.
      final c = ViewportCase.fuResponsiveMatrix[0];
      Object? thrown;
      try {
        await pumpViewportCase(tester, c, (context) => badLayout());
      } on Object catch (error) {
        thrown = error;
      }
      expect(thrown, isNotNull, reason: 'the overflow must not pass silently');
      expect(
        thrown,
        isA<TestFailure>().having(
          (f) => f.message,
          'message',
          contains('compact-320x568@1.5x'),
        ),
        reason: 'the failure must name the offending viewport case',
      );
    });

    testWidgets(
        'the same broken layout survives roomier viewports only when '
        'it truly fits', (tester) async {
      // A 400-px fixed child fits in the 1280-wide landscape case; this
      // demonstrates that the harness is measuring, not blanket-failing.
      const c = ViewportCase(
        name: 'landscape-1280x800',
        logicalSize: Size(1280, 800),
        devicePixelRatio: 2.0,
      );
      await pumpViewportCase(tester, c, (context) => badLayout());
    });
  });

  group('ViewportCase', () {
    test('matrix carries the FU-UI-001 documented scenarios', () {
      final names = ViewportCase.fuResponsiveMatrix.map((c) => c.name);
      expect(
        names,
        containsAll(<String>[
          'compact-320x568@1.5x',
          'phone-393x852-keyboard',
          'tablet-800x1280',
          'landscape-1280x800',
          'a11y-393x852@1.8x',
        ]),
      );
    });

    test('physical size math is correct (logical * ratio)', () {
      const c = ViewportCase(
        name: 'unit-100x200',
        logicalSize: Size(100, 200),
        devicePixelRatio: 2,
      );
      expect(c.logicalSize * c.devicePixelRatio, const Size(200, 400));
    });
  });

  group('expectActionReachable', () {
    testWidgets('passes when primary action is scrolled into view at 1.8x',
        (tester) async {
      final c = ViewportCase.fuResponsiveMatrix[4]; // a11y-393x852@1.8x
      var tapped = false;
      await pumpViewportCase(
        tester,
        c,
        (_) => SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 1000),
              FilledButton(
                onPressed: () => tapped = true,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      );
      await expectActionReachable(tester, find.text('Continue'));
      expect(tapped, isTrue);
    });

    testWidgets('fails when action is off-screen without scroll',
        (tester) async {
      final c = ViewportCase.fuResponsiveMatrix[5]; // a11y-320x568@2.0x
      await pumpViewportCase(
        tester,
        c,
        (_) => SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 1000),
              FilledButton(
                onPressed: () {},
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      );
      Object? thrown;
      try {
        await expectActionReachable(
          tester,
          find.text('Continue'),
          scrollIntoView: false,
        );
      } on Object catch (error) {
        thrown = error;
      }
      expect(thrown, isA<TestFailure>());
    });

    testWidgets('supports RTL textDirection on ViewportCase', (tester) async {
      const rtlCase = ViewportCase(
        name: 'rtl-phone',
        logicalSize: Size(393, 852),
        textDirection: TextDirection.rtl,
      );
      TextDirection? observed;
      await pumpViewportCase(
        tester,
        rtlCase,
        (context) {
          observed = Directionality.of(context);
          return const Text('مرحبا');
        },
      );
      expect(observed, TextDirection.rtl);
    });
  });
}
