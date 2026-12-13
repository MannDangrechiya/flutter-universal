// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

/// Scales its [child] down slightly when pressed.
class PressableScale extends StatefulWidget {
  /// Creates a [PressableScale] widget.
  const PressableScale({
    required this.child,
    this.onTap,
    this.scale = 0.96,
    super.key,
  });

  /// The child widget to animate.
  final Widget child;

  /// Optional tap callback, invoked when the press is released inside
  /// this widget.
  final VoidCallback? onTap;

  /// Target scale when pressed.
  final double scale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 110),
        child: widget.child,
      ),
    );
  }
}
