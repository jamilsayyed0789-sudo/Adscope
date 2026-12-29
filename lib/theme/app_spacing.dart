import 'package:flutter/material.dart';

/// Spacing, border radius, and responsive layout helpers for Adsscope.
abstract final class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 9999.0;

  /// Max content width for larger Android tablets/foldables so forms and cards
  /// remain readable while filling standard phones edge-to-edge with page padding.
  static const double maxContentWidth = 600.0;

  static EdgeInsets pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= 600 ? 24.0 : 16.0;
    return EdgeInsets.symmetric(horizontal: horizontal, vertical: 16.0);
  }
}
