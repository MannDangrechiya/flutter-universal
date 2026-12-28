// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Scales its [child] down slightly when pressed.
class PressableScale extends StatefulWidget {
  /// Creates a [PressableScale] widget.
  const PressableScale({
    required this.child,
    this.onTap,
    this.scale = 0.96,
    this.enabled = true,
    this.semanticsLabel,
    super.key,
  });

  /// The child widget to animate.
  final Widget child;

  /// Optional tap callback, invoked when the press is released inside
  /// this widget or activated via keyboard (Enter/Space).
  final VoidCallback? onTap;

  /// Target scale when pressed.
  final double scale;

  /// Whether taps and keyboard activation are enabled.
  final bool enabled;

  /// Optional semantic label for screen readers.
  final String? semanticsLabel;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  bool get _interactive => widget.enabled && widget.onTap != null;

  @override
  Widget build(BuildContext context) {
    Widget content = GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel:
          widget.enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 110),
        child: widget.child,
      ),
    );

    if (widget.onTap != null) {
      content = Focus(
        canRequestFocus: _interactive,
        onKeyEvent: (node, event) {
          if (!_interactive || event is! KeyDownEvent) {
            return KeyEventResult.ignored;
          }
          if (event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.space) {
            widget.onTap?.call();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Semantics(
          button: true,
          enabled: _interactive,
          label: widget.semanticsLabel,
          child: content,
        ),
      );
    }

    return content;
  }
}
