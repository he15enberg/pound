import 'package:flutter/material.dart';

/// Design tokens ported from `web/src/index.css` (values only, same OKLCH
/// source converted to sRGB hex — see web/ui-concepts.html for the reference
/// renders of both themes).
///
/// Muscle-activation colors are a deliberately separate palette from UI
/// chrome colors: "primary muscle" must never collide visually with
/// "primary button" or "destructive action".
class AppColors {
  AppColors._();

  // ---- Dark theme (default) ----
  static const darkBackground = Color(0xFF040405);
  static const darkCard = Color(0xFF131317);
  static const darkMuted = Color(0xFF1C1C20);
  static const darkSecondary = Color(0xFF26262B);
  static const darkAccent = Color(0xFF303036);
  static const darkForeground = Color(0xFFF5F5F6);
  static const darkMutedForeground = Color(0xFF8E8E95);
  static const darkBorder = Color(0x17FFFFFF); // white @ ~9%
  static const darkDestructive = Color(0xFFDF202E);

  // ---- Light theme ----
  static const lightBackground = Color(0xFFFAFAFC);
  static const lightCard = Color(0xFFEEEEF1);
  static const lightMuted = Color(0xFFE1E1E5);
  static const lightSecondary = Color(0xFFD3D4D9);
  static const lightAccent = Color(0xFFC6C7CC);
  static const lightForeground = Color(0xFF0F0F12);
  static const lightMutedForeground = Color(0xFF57575F);
  static const lightBorder = Color(0x17000000); // black @ ~9%
  static const lightDestructive = Color(0xFFCC272E);

  // ---- Brand accent (UI chrome only — buttons, links, focus rings) ----
  static const brandDark = Color(0xFF6875F6);
  static const brandLight = Color(0xFF5057DC);

  // ---- Muscle activation palette (used by both themes, tuned per theme) ----
  static const musclePrimaryDark = Color(0xFFFC3657);
  static const muscleSecondaryDark = Color(0xFFF7A224);
  static const muscleInactiveDark = Color(0xFF4C4C51);

  static const musclePrimaryLight = Color(0xFFD31E43);
  static const muscleSecondaryLight = Color(0xFFC26F00);
  static const muscleInactiveLight = Color(0xFFBDBDC1);
}

/// Theme-aware accessor so features don't need to branch on
/// `Theme.of(context).brightness` themselves for muscle colors, which live
/// outside Flutter's built-in ColorScheme on purpose (see AppColors doc).
class MuscleColors {
  final Color primary;
  final Color secondary;
  final Color inactive;

  const MuscleColors({
    required this.primary,
    required this.secondary,
    required this.inactive,
  });

  static const dark = MuscleColors(
    primary: AppColors.musclePrimaryDark,
    secondary: AppColors.muscleSecondaryDark,
    inactive: AppColors.muscleInactiveDark,
  );

  static const light = MuscleColors(
    primary: AppColors.musclePrimaryLight,
    secondary: AppColors.muscleSecondaryLight,
    inactive: AppColors.muscleInactiveLight,
  );

  static MuscleColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
