/// Widget-test harnesses for the Flutter Universal responsive matrix.
///
/// Implements the verification matrix from FU-UI-001 as executable tests:
/// each [ViewportCase] configures the test surface (logical size, pixel
/// ratio, text scaling, keyboard insets, safe-area padding), pumps the
/// widget under test, exercises an optional interaction, and rethrows any
/// layout exception with the case label attached — so an overflow failure
/// names the exact viewport/scale combination that produced it.
library;

export 'src/matrix.dart';
export 'src/viewport_case.dart';
