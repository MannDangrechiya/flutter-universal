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
    final bool enabled = onPressed != null;
    final TextStyle? baseStyle = Theme.of(context).textTheme.labelLarge;
    final TextStyle effectiveStyle = enabled
        ? (baseStyle ?? const TextStyle())
        : (baseStyle ?? const TextStyle()).copyWith(
            color: (baseStyle?.color ?? Colors.white).withValues(alpha: 0.45),
          );

    Widget button = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.white.withValues(alpha: enabled ? 0.16 : 0.06),
          child: InkWell(
            borderRadius: BorderRadius.circular(borderRadius),
            onTap: onPressed,
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(
                  color: Colors.white.withValues(alpha: enabled ? 0.30 : 0.12),
                ),
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: effectiveStyle,
              ),
            ),
          ),
        ),
      ),
    );

    button = Semantics(
      button: true,
      enabled: enabled,
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: button,
    );

    if (tooltip != null) {
      button = Tooltip(
        message: tooltip,
        child: button,
      );
    }

    return button;
  }
}
