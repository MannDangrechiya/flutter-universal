// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

/// A compact pill badge for displaying status text.
///
/// The badge sizes itself to its content (`mainAxisSize.min`) and never
/// imposes fixed widths, so it stays overflow-safe even at large text
/// scale factors. Long labels wrap to [maxLines] and ellipsize.
class StatusBadge extends StatelessWidget {
  /// Creates a [StatusBadge].
  const StatusBadge({
    required this.label,
    this.color = Colors.blue,
    this.fontSize = 12,
    this.maxLines = 2,
    this.semanticsLabel,
    super.key,
  });

  /// Status label text.
  final String label;

  /// Accent color for the badge.
  final Color color;

  /// Font size of the label text.
  final double fontSize;

  /// Maximum number of lines the label may occupy before ellipsizing.
  final int maxLines;

  /// Optional semantic label announced by screen readers. Falls back to
  /// [label] when `null`.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final Widget badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        softWrap: true,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    if (semanticsLabel != null) {
      return Semantics(
        label: semanticsLabel,
        excludeSemantics: true,
        child: badge,
      );
    }

    return badge;
  }
}
