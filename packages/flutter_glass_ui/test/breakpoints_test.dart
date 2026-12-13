// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_glass_ui/flutter_glass_ui.dart';

void main() {
  group('WindowSize.of', () {
    test('classifies boundary values', () {
      expect(WindowSize.of(0), WindowSize.mobile);
      expect(WindowSize.of(599), WindowSize.mobile);
      expect(WindowSize.of(600), WindowSize.tablet);
      expect(WindowSize.of(1023), WindowSize.tablet);
      expect(WindowSize.of(1024), WindowSize.desktop);
      expect(WindowSize.of(2000), WindowSize.desktop);
    });
  });

  group('WindowSize.ofContext', () {
    testWidgets('reads width from MediaQuery', (tester) async {
      late WindowSize size;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(599, 800)),
            child: Builder(
              builder: (context) {
                size = WindowSize.ofContext(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(size, WindowSize.mobile);
    });

    testWidgets('reads tablet width from MediaQuery', (tester) async {
      late WindowSize size;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(1024, 800)),
            child: Builder(
              builder: (context) {
                size = WindowSize.ofContext(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(size, WindowSize.desktop);
    });
  });

  group('AppBreakpoints.classify', () {
    test('delegates to WindowSize.of', () {
      expect(AppBreakpoints.classify(599), WindowSize.mobile);
      expect(AppBreakpoints.classify(600), WindowSize.tablet);
      expect(AppBreakpoints.classify(1024), WindowSize.desktop);
    });
  });

  group('AppBreakpoints booleans', () {
    test('boundary values 599/600/1023/1024', () {
      expect(AppBreakpoints.isMobile(599), isTrue);
      expect(AppBreakpoints.isMobile(600), isFalse);
      expect(AppBreakpoints.isTablet(599), isFalse);
      expect(AppBreakpoints.isTablet(600), isTrue);
      expect(AppBreakpoints.isTablet(1023), isTrue);
      expect(AppBreakpoints.isTablet(1024), isFalse);
      expect(AppBreakpoints.isDesktop(1023), isFalse);
      expect(AppBreakpoints.isDesktop(1024), isTrue);
    });
  });
}
