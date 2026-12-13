// ignore_for_file: deprecated_member_use
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_glass_ui/flutter_glass_ui.dart';

void main() {
  testWidgets('renders child', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GlassCard(child: const Text('Inside the card')),
        ),
      ),
    );
    expect(find.text('Inside the card'), findsOneWidget);
  });

  testWidgets('applies border radius', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GlassCard(
            borderRadius: 24,
            child: const SizedBox(width: 100, height: 50),
          ),
        ),
      ),
    );
    final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
    expect(clip.borderRadius, BorderRadius.circular(24));
  });

  testWidgets('uses a BackdropFilter blur with sigma 10 by default',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: GlassCard(child: const SizedBox.shrink())),
      ),
    );
    final filter = tester.widget<BackdropFilter>(find.byType(BackdropFilter));
    expect(filter.filter, isA<ImageFilter>());
    final blur = filter.filter as ImageFilter;
    // ImageFilter.blur exposes sigma via toString in tests.
    expect(blur.toString(), contains('10.0'));
  });

  testWidgets('default borderRadius is 16', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: GlassCard(child: const SizedBox.shrink())),
      ),
    );
    final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
    expect(clip.borderRadius, BorderRadius.circular(16));
  });
}
