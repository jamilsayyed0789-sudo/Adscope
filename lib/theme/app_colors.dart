import 'package:flutter/material.dart';

/// Adsscope color palette and semantic surface tokens.
abstract final class AppColors {
  // Core surfaces
  static const Color background = Color(0xFF0B1020);
  static const Color surface = Color(0xFF151D30);
  static const Color surfaceElevated = Color(0xFF1C263F);
  static const Color surfaceSubtle = Color(0xFF111829);

  // Brand accents
  static const Color primary = Color(0xFF635BFF);
  static const Color primaryContainer = Color(0xFF1E1B4B);
  static const Color onPrimaryContainer = Color(0xFFE2DFFF);

  static const Color secondary = Color(0xFF00C2A8);
  static const Color secondaryContainer = Color(0xFF00382F);
  static const Color onSecondaryContainer = Color(0xFF65FADE);

  // Semantic statuses
  static const Color success = Color(0xFF22C55E);
  static const Color successContainer = Color(0xFF052E16);
  static const Color onSuccessContainer = Color(0xFF6BFF8F);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningContainer = Color(0xFF451A03);
  static const Color onWarningContainer = Color(0xFFFFDDB8);

  static const Color error = Color(0xFFEF4444);
  static const Color errorContainer = Color(0xFF450A0A);
  static const Color onErrorContainer = Color(0xFFFFDAD7);

  // Typography & borders
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0A8B8);
  static const Color border = Color(0xFF263149);
  static const Color borderSubtle = Color(0xFF1E273D);
}
