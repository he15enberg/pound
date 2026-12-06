import 'package:flutter/material.dart';

import '../../utils/constants/colors.dart';

/// Pound design tokens: the one place for colours, spacing and radii.
///
/// Widgets read colours through `context.p` (light/dark resolved by the theme), and use [PSpacing] / [PRadius]
/// for sizes. No `isDark ? … : …` and no raw `Color(…)` in screens.
@immutable
class PColors extends ThemeExtension<PColors> {
  const PColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceRaised,
    required this.chip,
    required this.divider,
    required this.border,
    required this.textPrimary,
    required this.textMuted,
    required this.primary,
    required this.primarySoft,
    required this.onPrimary,
    required this.success,
    required this.successSoft,
    required this.error,
    required this.warning,
    required this.navBar,
    required this.navIndicator,
    required this.musclePrimary,
    required this.muscleSecondary,
    required this.muscleInactive,
  });

  /// Page background.
  final Color background;

  /// Cards and list containers.
  final Color surface;

  /// Section containers that hold cards.
  final Color surfaceMuted;

  /// Cards placed on a muted section, sheets.
  final Color surfaceRaised;

  /// Chips, pills and small badges.
  final Color chip;

  /// Row separators inside lists.
  final Color divider;

  /// Card outlines.
  final Color border;

  final Color textPrimary;

  /// Secondary text: captions, dates, hints.
  final Color textMuted;

  final Color primary;

  /// Tinted primary background (highlights, selected states).
  final Color primarySoft;

  /// Text and icons on [primary].
  final Color onPrimary;

  final Color success;

  /// Tinted success background (done sets, completed days).
  final Color successSoft;
  final Color error;
  final Color warning;

  final Color navBar;
  final Color navIndicator;

  /// Muscle map: target muscles.
  final Color musclePrimary;

  /// Muscle map: secondary muscles.
  final Color muscleSecondary;

  /// Muscle map: untrained muscles.
  final Color muscleInactive;

  static final light = PColors(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceMuted: AppColors.lightSurfaceMuted,
    surfaceRaised: AppColors.lightSurfaceRaised,
    chip: AppColors.lightChip,
    divider: AppColors.lightBorder,
    border: AppColors.lightBorder,
    textPrimary: AppColors.lightText,
    textMuted: AppColors.lightTextMuted,
    primary: AppColors.primaryDeep,
    primarySoft: AppColors.primaryDeep.withValues(alpha: 0.14),
    onPrimary: AppColors.onPrimary,
    success: AppColors.success,
    successSoft: AppColors.success.withValues(alpha: 0.14),
    error: AppColors.errorLight,
    warning: AppColors.warning,
    navBar: AppColors.lightSurface,
    navIndicator: AppColors.primaryDeep.withValues(alpha: 0.14),
    musclePrimary: AppColors.musclePrimaryLight,
    muscleSecondary: AppColors.muscleSecondaryLight,
    muscleInactive: AppColors.muscleInactiveLight,
  );

  static final dark = PColors(
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceMuted: AppColors.darkSurfaceMuted,
    surfaceRaised: AppColors.darkSurfaceRaised,
    chip: AppColors.darkChip,
    divider: AppColors.darkBorder,
    border: AppColors.darkBorder,
    textPrimary: AppColors.darkText,
    textMuted: AppColors.darkTextMuted,
    primary: AppColors.primary,
    primarySoft: AppColors.primary.withValues(alpha: 0.18),
    onPrimary: AppColors.onPrimary,
    success: AppColors.success,
    successSoft: AppColors.success.withValues(alpha: 0.16),
    error: AppColors.error,
    warning: AppColors.warning,
    navBar: AppColors.darkSurface,
    navIndicator: AppColors.primary.withValues(alpha: 0.18),
    musclePrimary: AppColors.musclePrimaryDark,
    muscleSecondary: AppColors.muscleSecondaryDark,
    muscleInactive: AppColors.muscleInactiveDark,
  );

  @override
  PColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceRaised,
    Color? chip,
    Color? divider,
    Color? border,
    Color? textPrimary,
    Color? textMuted,
    Color? primary,
    Color? primarySoft,
    Color? onPrimary,
    Color? success,
    Color? successSoft,
    Color? error,
    Color? warning,
    Color? navBar,
    Color? navIndicator,
    Color? musclePrimary,
    Color? muscleSecondary,
    Color? muscleInactive,
  }) => PColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    surfaceRaised: surfaceRaised ?? this.surfaceRaised,
    chip: chip ?? this.chip,
    divider: divider ?? this.divider,
    border: border ?? this.border,
    textPrimary: textPrimary ?? this.textPrimary,
    textMuted: textMuted ?? this.textMuted,
    primary: primary ?? this.primary,
    primarySoft: primarySoft ?? this.primarySoft,
    onPrimary: onPrimary ?? this.onPrimary,
    success: success ?? this.success,
    successSoft: successSoft ?? this.successSoft,
    error: error ?? this.error,
    warning: warning ?? this.warning,
    navBar: navBar ?? this.navBar,
    navIndicator: navIndicator ?? this.navIndicator,
    musclePrimary: musclePrimary ?? this.musclePrimary,
    muscleSecondary: muscleSecondary ?? this.muscleSecondary,
    muscleInactive: muscleInactive ?? this.muscleInactive,
  );

  @override
  PColors lerp(ThemeExtension<PColors>? other, double t) {
    if (other is! PColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return PColors(
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceMuted: c(surfaceMuted, other.surfaceMuted),
      surfaceRaised: c(surfaceRaised, other.surfaceRaised),
      chip: c(chip, other.chip),
      divider: c(divider, other.divider),
      border: c(border, other.border),
      textPrimary: c(textPrimary, other.textPrimary),
      textMuted: c(textMuted, other.textMuted),
      primary: c(primary, other.primary),
      primarySoft: c(primarySoft, other.primarySoft),
      onPrimary: c(onPrimary, other.onPrimary),
      success: c(success, other.success),
      successSoft: c(successSoft, other.successSoft),
      error: c(error, other.error),
      warning: c(warning, other.warning),
      navBar: c(navBar, other.navBar),
      navIndicator: c(navIndicator, other.navIndicator),
      musclePrimary: c(musclePrimary, other.musclePrimary),
      muscleSecondary: c(muscleSecondary, other.muscleSecondary),
      muscleInactive: c(muscleInactive, other.muscleInactive),
    );
  }
}

/// Spacing scale (logical pixels).
abstract final class PSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double section = 32;

  /// Left/right padding of page content.
  static const double page = lg;
}

/// Corner radii.
abstract final class PRadius {
  static const double xs = 6;
  static const double sm = 10;

  /// Cards, list containers, inputs (the app's default).
  static const double md = 14;
  static const double lg = 20;

  /// Fully rounded (pills, circular chips).
  static const double pill = 100;

  static BorderRadius get card => BorderRadius.circular(md);
}

/// `context.p.surface` etc.
extension PTokensContext on BuildContext {
  PColors get p => Theme.of(this).extension<PColors>() ?? PColors.dark;
}
