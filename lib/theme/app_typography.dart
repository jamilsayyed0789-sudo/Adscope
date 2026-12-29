import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography hierarchy configured for the Inter font family.
abstract final class AppTypography {
  static const String fontFamily = 'Inter';
  static const List<String> fontFamilyFallback = ['Roboto', 'sans-serif'];

  static TextStyle _inter({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    double letterSpacing = 0.0,
    Color color = AppColors.textPrimary,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height / fontSize,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextTheme get textTheme => TextTheme(
        displaySmall: _inter(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          height: 34,
          letterSpacing: -0.4,
        ),
        headlineMedium: _inter(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          height: 30,
          letterSpacing: -0.3,
        ),
        headlineSmall: _inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          height: 26,
          letterSpacing: -0.2,
        ),
        titleLarge: _inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          height: 24,
          letterSpacing: -0.1,
        ),
        titleMedium: _inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 22,
        ),
        titleSmall: _inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 20,
        ),
        bodyLarge: _inter(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          height: 22,
        ),
        bodyMedium: _inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 20,
        ),
        bodySmall: _inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 16,
          letterSpacing: 0.1,
          color: AppColors.textSecondary,
        ),
        labelLarge: _inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 20,
          letterSpacing: 0.1,
        ),
        labelMedium: _inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 16,
          letterSpacing: 0.2,
        ),
        labelSmall: _inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 16,
          letterSpacing: 0.2,
          color: AppColors.textSecondary,
        ),
      );

  /// Applies tabular numerals for metrics, counters, and phone numbers.
  static TextStyle tabular(TextStyle? base) => (base ?? const TextStyle()).copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
