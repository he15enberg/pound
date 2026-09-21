import 'package:flutter/material.dart';

/// The 7-step type scale from `web/src/index.css`, ported 1:1 (rem -> logical
/// pixels at 16px base). Headings/numbers use Space Grotesk; body text uses
/// Inter — kept as named styles here rather than only living inside
/// [ThemeData.textTheme] so screens can reach for `AppTextStyles.label` etc.
/// directly without hunting through Material's slot names.
class AppTextStyles {
  AppTextStyles._();

  static const _heading = 'SpaceGroteskVariable';
  static const _body = 'InterVariable';

  static TextStyle display(Color color) => TextStyle(
        fontFamily: _heading,
        fontSize: 44,
        height: 48 / 44,
        letterSpacing: -0.02 * 44,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle h1(Color color) => TextStyle(
        fontFamily: _heading,
        fontSize: 31,
        height: 38 / 31,
        letterSpacing: -0.01 * 31,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle h2(Color color) => TextStyle(
        fontFamily: _heading,
        fontSize: 25,
        height: 32 / 25,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle h3(Color color) => TextStyle(
        fontFamily: _heading,
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle body(Color color) => TextStyle(
        fontFamily: _body,
        fontSize: 16,
        height: 26 / 16,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle caption(Color color) => TextStyle(
        fontFamily: _body,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle label(Color color) => TextStyle(
        fontFamily: _heading,
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.06 * 12,
        fontWeight: FontWeight.w600,
        color: color,
      );

  /// Tabular/lining numerals for weights, reps, timers — so logged numbers
  /// don't jitter as digits change.
  static TextStyle numeric(TextStyle base) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  static TextTheme build({required Color fg, required Color mutedFg}) {
    return TextTheme(
      displayLarge: display(fg),
      headlineLarge: h1(fg),
      headlineMedium: h2(fg),
      headlineSmall: h3(fg),
      titleLarge: h3(fg),
      bodyLarge: body(fg),
      bodyMedium: body(fg),
      bodySmall: caption(mutedFg),
      labelLarge: label(fg),
      labelMedium: label(mutedFg),
      labelSmall: label(mutedFg),
    );
  }
}
