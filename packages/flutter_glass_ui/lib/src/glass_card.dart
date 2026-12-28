// ignore_for_file: deprecated_member_use
import 'dart:ui';

import 'package:flutter/material.dart';

/// A frosted glass container that blurs whatever is painted behind it.
class GlassCard extends StatelessWidget {
  /// Creates a [GlassCard].
  const GlassCard({
    required this.child,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.all(16),
    this.blur = 10,
    this.tintColor,
    this.borderColor,
    super.key,
  });

  /// The widget below this card in the tree.
  final Widget child;

  /// Corner radius of the card.
  final double borderRadius;

  /// Inner padding of the card.
  final EdgeInsetsGeometry padding;

  /// Backdrop blur sigma applied on both axes.
  final double blur;

  /// Optional surface tint color. Defaults to 10% white.
  final Color? tintColor;

  /// Optional border color. Defaults to 20% white.
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: tintColor ?? Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ?? Colors.white.withValues(alpha: 0.20),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
