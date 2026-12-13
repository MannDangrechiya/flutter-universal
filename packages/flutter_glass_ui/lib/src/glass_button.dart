// ignore_for_file: deprecated_member_use
import 'dart:ui';

import 'package:flutter/material.dart';

/// A button with a frosted glass backdrop and subtle border.
class GlassButton extends StatelessWidget {
  /// Creates a [GlassButton].
  const GlassButton({
    required this.label,
    required this.onPressed,
    this.borderRadius = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    this.semanticsLabel,
    this.tooltip,
    super.key,
  });

  /// Button text label.
  final String label;

  /// Tap callback. When `null` the button is disabled and does not respond
  /// to taps.
  final VoidCallback? onPressed;

  /// Corner radius of the button.
  final double borderRadius;

  /// Inner padding of the button.
  final EdgeInsetsGeometry padding;

  /// Optional semantic label announced by screen readers. Falls back to
  /// [label] when `null`.
  final String? semanticsLabel;

  /// Optional message shown in a [Tooltip] on long-press or hover.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    Widget button = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.white.withValues(alpha: 0.16),
          child: InkWell(
            onTap: onPressed,
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ),
        ),
      ),
    );

    if (semanticsLabel != null) {
      button = Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: button,
      );
    }

    if (tooltip != null) {
      button = Tooltip(
        message: tooltip,
        child: button,
      );
    }

    return button;
  }
}
