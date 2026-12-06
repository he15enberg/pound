import 'package:flutter/material.dart';

/// Raw palette. Screens should read colours through `context.p` (see core/theme/p_tokens.dart),
/// which resolves light/dark; widget themes use these directly.
///
/// Values ported from web/src/index.css so the app and the web visualizer look the same.
class AppColors {
  AppColors._();

  // Brand (UI chrome only: buttons, links, focus, selection)
  static const Color primary = Color(0xFF6875F6);
  static const Color primaryDeep = Color(0xFF5057DC); // primary on light backgrounds
  static const Color onPrimary = Colors.white;

  // Status
  static const Color success = Color(0xFF2FB872);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDF202E);
  static const Color errorLight = Color(0xFFCC272E);
  static const Color info = Color(0xFF3B82F6);

  // Dark theme surfaces and text
  static const Color darkBackground = Color(0xFF040405);
  static const Color darkSurface = Color(0xFF131317);
  static const Color darkSurfaceMuted = Color(0xFF1C1C20);
  static const Color darkSurfaceRaised = Color(0xFF26262B);
  static const Color darkChip = Color(0xFF303036);
  static const Color darkBorder = Color(0x17FFFFFF); // white @ ~9%
  static const Color darkText = Color(0xFFF5F5F6);
  static const Color darkTextMuted = Color(0xFF8E8E95);

  // Light theme surfaces and text
  static const Color lightBackground = Color(0xFFFAFAFC);
  static const Color lightSurface = Colors.white;
  static const Color lightSurfaceMuted = Color(0xFFEEEEF1);
  static const Color lightSurfaceRaised = Colors.white;
  static const Color lightChip = Color(0xFFE1E1E5);
  static const Color lightBorder = Color(0x17000000); // black @ ~9%
  static const Color lightText = Color(0xFF0F0F12);
  static const Color lightTextMuted = Color(0xFF57575F);

  // Neutral greys
  static const Color grey = Color(0xFFC6C7CC);
  static const Color darkGrey = Color(0xFF8E8E95);
  static const Color darkerGrey = Color(0xFF4C4C51);
  static const Color buttonDisabled = Color(0xFFD3D4D9);

  // Muscle activation (kept apart from UI colours on purpose: "primary muscle" ≠ "primary button")
  static const Color musclePrimaryDark = Color(0xFFFC3657);
  static const Color muscleSecondaryDark = Color(0xFFF7A224);
  static const Color muscleInactiveDark = Color(0xFF4C4C51);
  static const Color musclePrimaryLight = Color(0xFFD31E43);
  static const Color muscleSecondaryLight = Color(0xFFC26F00);
  static const Color muscleInactiveLight = Color(0xFFBDBDC1);
}
