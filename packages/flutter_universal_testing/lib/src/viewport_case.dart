import 'dart:ui' show Size, TextDirection;

import 'package:flutter/widgets.dart' show EdgeInsets;

/// One configuration of the responsive verification surface.
///
/// Sizes are **logical** (device-independent) pixels. [devicePixelRatio]
/// maps them onto the test surface; [textScale] sets text scaling;
/// [viewInsets] simulates a visible keyboard; [padding] simulates notches
/// and system bars (FU-UI-001 insets guidance); [textDirection] sets LTR/RTL.
class ViewportCase {
  /// Creates a viewport case.
  const ViewportCase({
    required this.logicalSize,
    required this.name,
    this.devicePixelRatio = 3.0,
    this.textScale = 1.0,
    this.viewInsets = EdgeInsets.zero,
    this.padding = EdgeInsets.zero,
    this.textDirection = TextDirection.ltr,
  });

  /// Logical size of the test surface.
  final Size logicalSize;

  /// Stable label used in failure messages. Keep it deterministic.
  final String name;

  /// Device pixel ratio for the simulated screen.
  final double devicePixelRatio;

  /// Text scale factor (1.0 = system default).
  final double textScale;

  /// Simulated keyboard/status insets. Use non-zero [EdgeInsets] for a
  /// keyboard-open form scenario.
  final EdgeInsets viewInsets;

  /// Simulated safe-area padding (notches, system bars).
  final EdgeInsets padding;

  /// Text directionality for the test surface ([TextDirection.ltr] or
  /// [TextDirection.rtl]).
  final TextDirection textDirection;

  /// The FU-UI-001 minimum matrix. Projects SHOULD extend rather than
  /// replace it; a replaced matrix must be justified in the project's docs.
  static const List<ViewportCase> fuResponsiveMatrix = [
    ViewportCase(
      name: 'compact-320x568@1.5x',
      logicalSize: Size(320, 568),
      textScale: 1.5,
    ),
    ViewportCase(
      name: 'phone-393x852-keyboard',
      logicalSize: Size(393, 852),
      viewInsets: EdgeInsets.only(bottom: 291),
    ),
    ViewportCase(
      name: 'tablet-800x1280',
      logicalSize: Size(800, 1280),
      devicePixelRatio: 2.0,
    ),
    ViewportCase(
      name: 'landscape-1280x800',
      logicalSize: Size(1280, 800),
      devicePixelRatio: 2.0,
    ),
    ViewportCase(
      name: 'a11y-393x852@1.8x',
      logicalSize: Size(393, 852),
      textScale: 1.8,
    ),
    ViewportCase(
      name: 'a11y-320x568@2.0x',
      logicalSize: Size(320, 568),
      textScale: 2.0,
    ),
  ];

  @override
  String toString() => name;
}
