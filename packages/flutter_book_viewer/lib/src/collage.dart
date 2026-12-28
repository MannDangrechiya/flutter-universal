// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

/// Tolerance used when validating that a [CollageSlot] fits the unit square.
const double _kBoundsTolerance = 0.0001;

/// Represents a normalized slot inside a collage page (`0.0` to `1.0`).
///
/// [left], [top], [width] and [height] are fractions of the page size. The
/// constructor asserts that the slot stays within the unit square:
/// `left` and `top` must be non-negative and `left + width` / `top + height`
/// must not exceed `1.0` (plus a small tolerance of `0.0001`).
@immutable
class CollageSlot {
  /// Creates a [CollageSlot].
  ///
  /// Throws an [ArgumentError] if the slot extends outside the unit square.
  CollageSlot({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  }) {
    final problems = _boundsProblems(left, top, width, height);
    if (problems != null) throw ArgumentError(problems);
  }

  /// Returns a description of the first bounds violation, or `null` when the
  /// slot fits the unit square (within the `0.0001` tolerance).
  static String? _boundsProblems(
    double left,
    double top,
    double width,
    double height,
  ) {
    if (left < -_kBoundsTolerance) {
      return 'left must be >= 0 (was $left)';
    }
    if (top < -_kBoundsTolerance) {
      return 'top must be >= 0 (was $top)';
    }
    if (width < -_kBoundsTolerance) {
      return 'width must be >= 0 (was $width)';
    }
    if (height < -_kBoundsTolerance) {
      return 'height must be >= 0 (was $height)';
    }
    if (left + width > 1 + _kBoundsTolerance) {
      return 'left + width must be <= 1 (was ${left + width})';
    }
    if (top + height > 1 + _kBoundsTolerance) {
      return 'top + height must be <= 1 (was ${top + height})';
    }
    return null;
  }

  /// Normalized left offset (`0.0` to `1.0`).
  final double left;

  /// Normalized top offset (`0.0` to `1.0`).
  final double top;

  /// Normalized width (`0.0` to `1.0`).
  final double width;

  /// Normalized height (`0.0` to `1.0`).
  final double height;

  /// The right edge of the slot as a normalized fraction (`left + width`).
  double get right => left + width;

  /// The bottom edge of the slot as a normalized fraction (`top + height`).
  double get bottom => top + height;

  /// Creates a copy of this slot with the given fields replaced.
  ///
  /// Fields left as `null` keep their current values. The copy is validated
  /// by the constructor just like any other [CollageSlot].
  CollageSlot copyWith({
    double? left,
    double? top,
    double? width,
    double? height,
  }) {
    return CollageSlot(
      left: left ?? this.left,
      top: top ?? this.top,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CollageSlot &&
          other.left == left &&
          other.top == top &&
          other.width == width &&
          other.height == height;

  @override
  int get hashCode => Object.hash(left, top, width, height);

  @override
  String toString() =>
      'CollageSlot(left: $left, top: $top, width: $width, height: $height)';
}

/// Ready-made normalized collage layouts.
///
/// Every template returns slots within the unit square with a small gap of
/// `0.01` between the tiles.
abstract final class CollageTemplates {
  /// Two slots side by side, filling the full height.
  static List<CollageSlot> twoUp() {
    return <CollageSlot>[
      CollageSlot(left: 0, top: 0, width: 0.495, height: 1),
      CollageSlot(left: 0.505, top: 0, width: 0.495, height: 1),
    ];
  }

  /// Three slots: one large tile on the left, two stacked on the right.
  static List<CollageSlot> threeUp() {
    return <CollageSlot>[
      CollageSlot(left: 0, top: 0, width: 0.495, height: 1),
      CollageSlot(left: 0.505, top: 0, width: 0.495, height: 0.495),
      CollageSlot(left: 0.505, top: 0.505, width: 0.495, height: 0.495),
    ];
  }

  /// Four slots in a two-by-two grid.
  static List<CollageSlot> quad() {
    return <CollageSlot>[
      CollageSlot(left: 0, top: 0, width: 0.495, height: 0.495),
      CollageSlot(left: 0.505, top: 0, width: 0.495, height: 0.495),
      CollageSlot(left: 0, top: 0.505, width: 0.495, height: 0.495),
      CollageSlot(left: 0.505, top: 0.505, width: 0.495, height: 0.495),
    ];
  }

  /// One big hero tile on the top (~60% height) with two tiles below.
  static List<CollageSlot> hero() {
    return <CollageSlot>[
      CollageSlot(left: 0, top: 0, width: 1, height: 0.59),
      CollageSlot(left: 0, top: 0.6, width: 0.495, height: 0.4),
      CollageSlot(left: 0.505, top: 0.6, width: 0.495, height: 0.4),
    ];
  }

  /// Five slots: two equal tiles on top, three equal tiles on bottom.
  static List<CollageSlot> fiveUp() {
    return <CollageSlot>[
      CollageSlot(left: 0, top: 0, width: 0.495, height: 0.495),
      CollageSlot(left: 0.505, top: 0, width: 0.495, height: 0.495),
      CollageSlot(left: 0, top: 0.505, width: 0.326, height: 0.495),
      CollageSlot(left: 0.337, top: 0.505, width: 0.326, height: 0.495),
      CollageSlot(left: 0.674, top: 0.505, width: 0.326, height: 0.495),
    ];
  }

  /// Six slots in a two-row by three-column grid.
  static List<CollageSlot> sixUp() {
    return <CollageSlot>[
      CollageSlot(left: 0, top: 0, width: 0.326, height: 0.495),
      CollageSlot(left: 0.337, top: 0, width: 0.326, height: 0.495),
      CollageSlot(left: 0.674, top: 0, width: 0.326, height: 0.495),
      CollageSlot(left: 0, top: 0.505, width: 0.326, height: 0.495),
      CollageSlot(left: 0.337, top: 0.505, width: 0.326, height: 0.495),
      CollageSlot(left: 0.674, top: 0.505, width: 0.326, height: 0.495),
    ];
  }
}

/// Lays out [children] inside an [AspectRatio] box using normalized
/// [CollageSlot] positions.
///
/// The available space is measured with a [LayoutBuilder] and each child is
/// placed in a [Stack] through a [Positioned] widget whose fractional
/// `left`/`top`/`width`/`height` are computed from the slot values and the
/// current constraints.
///
/// Throws an [ArgumentError] if `slots.length != children.length` or if any
/// slot falls outside the unit square.
class CollageGrid extends StatelessWidget {
  /// Creates a [CollageGrid].
  ///
  /// Throws an [ArgumentError] if [slots] and [children] have different
  /// lengths or if any slot is out of bounds.
  CollageGrid({
    required this.slots,
    required this.children,
    this.aspectRatio = 1.0,
    this.padding,
    super.key,
  }) {
    if (slots.length != children.length) {
      throw ArgumentError(
        'slots.length (${slots.length}) must match '
        'children.length (${children.length})',
      );
    }
    for (final (index, slot) in slots.indexed) {
      final problems = CollageSlot._boundsProblems(
        slot.left,
        slot.top,
        slot.width,
        slot.height,
      );
      if (problems != null) {
        throw ArgumentError('Slot $index is out of bounds: $problems');
      }
    }
  }

  /// Normalized slots describing where each child is placed.
  final List<CollageSlot> slots;

  /// Widgets placed into [slots]; must have the same length as [slots].
  final List<Widget> children;

  /// Aspect ratio (width / height) of the collage surface.
  final double aspectRatio;

  /// Optional padding applied around the collage surface.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                for (var i = 0; i < children.length; i++)
                  Positioned(
                    left: slots[i].left * constraints.maxWidth,
                    top: slots[i].top * constraints.maxHeight,
                    width: slots[i].width * constraints.maxWidth,
                    height: slots[i].height * constraints.maxHeight,
                    child: children[i],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
