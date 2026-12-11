// Preserves Flutter <3.47 compatibility (sdk: >=3.6.0 <4.0.0).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'viewport_case.dart';

/// Pumps the widget under test into [c]'s configured surface, runs
/// [exercise] (when provided) inside the matching context, then fails with a
/// labeled message if any exception occurred during pump, settle, or the
/// exercise — so a failure reads
/// `viewport case compact-320x568@1.5x raised an exception: …`.
///
/// Usage (one case per `testWidgets` for clean failure reporting):
///
/// ```dart
/// for (final c in ViewportCase.fuResponsiveMatrix) {
///   testWidgets('login form adapts to ${c.name}', (tester) async {
///     await pumpViewportCase(tester, c, (context) => const LoginForm());
///     // ... optional assertions using tester ...
///   });
/// }
/// ```
///
/// Exceptions raised during layout are collected through the framework's
/// supported `takeException` channel (drained fully, so no exception leaks
/// into the end-of-test bookkeeping); exceptions thrown by [exercise] are
/// caught and reported under the same label. Nothing is ever swallowed.
Future<void> pumpViewportCase(
  WidgetTester tester,
  ViewportCase c,
  WidgetBuilder builder, {
  Future<void> Function(BuildContext context)? exercise,
  bool settle = true,
}) async {
  tester.view.physicalSize = c.logicalSize * c.devicePixelRatio;
  tester.view.devicePixelRatio = c.devicePixelRatio;
  addTearDown(tester.view.reset);

  final mediaQuery = MediaQueryData(
    size: c.logicalSize,
    devicePixelRatio: c.devicePixelRatio,
    textScaler: TextScaler.linear(c.textScale),
    viewInsets: c.viewInsets,
    padding: c.padding,
  );

  // MaterialApp supplies Localizations (Material + Widgets) and default
  // theme plumbing; the MediaQuery placed BELOW it overrides the one
  // MaterialApp derives from the window, so insets and text scaling reach
  // the widget tree exactly as configured by the ViewportCase.
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, _) => MediaQuery(
        data: mediaQuery,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Material(
            child: Builder(key: viewportHookKey, builder: builder),
          ),
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();

  Object? exerciseError;
  if (exercise != null) {
    try {
      await exercise(tester.element(find.byKey(viewportHookKey)));
    } on Object catch (error) {
      exerciseError = error;
    }
  }

  // Drain every framework-captured exception so the end-of-test bookkeeping
  // sees none of them; we own the failure message instead.
  final exceptions = <Object>[];
  while (true) {
    final exception = tester.takeException();
    if (exception == null) break;
    exceptions.add(exception);
  }

  if (exerciseError != null) {
    fail('viewport case ${c.name} — exercise threw: $exerciseError');
  }
  if (exceptions.isNotEmpty) {
    final first = exceptions.first;
    final rest =
        exceptions.length > 1 ? ' (+${exceptions.length - 1} more)' : '';
    fail('viewport case ${c.name} raised an exception: $first$rest');
  }
}

/// Key locating the harness-owned [Builder] that hosts the case widget.
const viewportHookKey = ValueKey('flutter_universal_testing.viewportCase');
