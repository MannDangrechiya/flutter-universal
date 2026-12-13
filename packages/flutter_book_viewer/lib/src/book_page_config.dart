// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

/// Configuration for a single book page.
@immutable
class BookPageConfig {
  /// Creates a [BookPageConfig].
  const BookPageConfig({
    this.aspectRatio = 1.0,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor = Colors.white,
  });

  /// Page aspect ratio (width / height).
  final double aspectRatio;

  /// Inner padding of the page.
  final EdgeInsetsGeometry padding;

  /// Background color of the page.
  final Color backgroundColor;

  /// Creates a copy of this config with the given fields replaced.
  ///
  /// Fields left as `null` keep their current values.
  BookPageConfig copyWith({
    double? aspectRatio,
    EdgeInsetsGeometry? padding,
    Color? backgroundColor,
  }) {
    return BookPageConfig(
      aspectRatio: aspectRatio ?? this.aspectRatio,
      padding: padding ?? this.padding,
      backgroundColor: backgroundColor ?? this.backgroundColor,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookPageConfig &&
          other.aspectRatio == aspectRatio &&
          other.padding == padding &&
          other.backgroundColor == backgroundColor;

  @override
  int get hashCode => Object.hash(aspectRatio, padding, backgroundColor);

  @override
  String toString() => 'BookPageConfig('
      'aspectRatio: $aspectRatio, padding: $padding, '
      'backgroundColor: $backgroundColor)';
}
