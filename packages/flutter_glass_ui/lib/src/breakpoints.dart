// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

/// The size class of a window or surface, derived from its width.
enum WindowSize {
  /// Width below [AppBreakpoints.mobile].
  mobile,

  /// Width from [AppBreakpoints.mobile] up to (but excluding) [AppBreakpoints.tablet].
  tablet,

  /// Width at or above [AppBreakpoints.tablet].
  desktop;

  /// Classifies [width] into a [WindowSize].
  ///
  /// Uses the same breakpoints as [AppBreakpoints]:
  /// - `width < 600` → [WindowSize.mobile]
  /// - `600 <= width < 1024` → [WindowSize.tablet]
  /// - `width >= 1024` → [WindowSize.desktop]
  static WindowSize of(double width) {
    if (width < AppBreakpoints.mobile) return WindowSize.mobile;
    if (width < AppBreakpoints.tablet) return WindowSize.tablet;
    return WindowSize.desktop;
  }

  /// Classifies the current window width from [MediaQuery] of [context].
  ///
  /// Throws if there is no [MediaQuery] ancestor.
  static WindowSize ofContext(BuildContext context) {
    return of(MediaQuery.sizeOf(context).width);
  }
}

/// Responsive layout breakpoints for mobile, tablet, and desktop.
abstract final class AppBreakpoints {
  /// Maximum width considered mobile.
  static const double mobile = 600;

  /// Maximum width considered tablet.
  static const double tablet = 1024;

  /// Returns `true` when [width] is mobile-sized.
  static bool isMobile(double width) => width < mobile;

  /// Returns `true` when [width] is tablet-sized.
  static bool isTablet(double width) => width >= mobile && width < tablet;

  /// Returns `true` when [width] is desktop-sized.
  static bool isDesktop(double width) => width >= tablet;

  /// Classifies [width] into a [WindowSize], delegating to [WindowSize.of].
  static WindowSize classify(double width) => WindowSize.of(width);
}
