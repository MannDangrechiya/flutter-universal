// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

/// A row of dots showing which page of `count` is currently active.
///
/// The active dot is highlighted with [activeColor], slightly scaled up, and
/// made opaque; inactive dots use [inactiveColor]. Tapping a dot invokes
/// [onTap] with its index. The dots are laid out in a [Wrap], so an arbitrary
/// number of pages never overflows.
class PageIndicator extends StatelessWidget {
  /// Creates a [PageIndicator].
  const PageIndicator({
    required this.count,
    required this.activeIndex,
    this.onTap,
    this.activeColor = Colors.black,
    this.inactiveColor = Colors.black26,
    this.dotSize = 8,
    super.key,
  })  : assert(count >= 0, 'count must be non-negative'),
        assert(
          activeIndex >= 0 && activeIndex < count || count == 0,
          'activeIndex must be within [0, count)',
        );

  /// Total number of dots to render.
  final int count;

  /// Index of the currently active dot.
  final int activeIndex;

  /// Called with the tapped dot's index, or `null` to disable taps.
  final ValueChanged<int>? onTap;

  /// Color of the active dot.
  final Color activeColor;

  /// Color of inactive dots.
  final Color inactiveColor;

  /// Base diameter of each dot.
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: dotSize / 2,
      runSpacing: dotSize / 2,
      children: [
        for (var i = 0; i < count; i++)
          _PageIndicatorDot(
            index: i,
            count: count,
            size: dotSize,
            active: i == activeIndex,
            activeColor: activeColor,
            inactiveColor: inactiveColor,
            onTap: onTap == null ? null : () => onTap!(i),
          ),
      ],
    );
  }
}

class _PageIndicatorDot extends StatelessWidget {
  const _PageIndicatorDot({
    required this.index,
    required this.count,
    required this.size,
    required this.active,
    required this.activeColor,
    required this.inactiveColor,
    this.onTap,
  });

  final int index;
  final int count;
  final double size;
  final bool active;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? activeColor : inactiveColor;
    final dot = Container(
      key: ValueKey('page_indicator_dot_$index'),
      width: active ? size * 1.25 : size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size),
      ),
    );
    if (onTap == null) {
      return dot;
    }
    return Semantics(
      button: true,
      selected: active,
      label: 'Page ${index + 1} of $count',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: dot,
          ),
        ),
      ),
    );
  }
}
