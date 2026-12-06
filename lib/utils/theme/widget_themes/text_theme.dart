import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/constants.dart';

/// Light & dark text themes. Headlines use the display font; everything else the body font.
class PTextTheme {
  PTextTheme._();

  static TextTheme build({required bool dark}) {
    final text = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    TextStyle s(double size, FontWeight w, Color c, {bool display = false}) => TextStyle(
      fontSize: size,
      fontWeight: w,
      color: c,
      fontFamily: display ? AppConstants.displayFontFamily : AppConstants.fontFamily,
    );
    return TextTheme(
      displayLarge: s(48, FontWeight.w700, text, display: true),
      displayMedium: s(40, FontWeight.w700, text, display: true),
      displaySmall: s(32, FontWeight.w700, text, display: true),
      headlineLarge: s(28, FontWeight.w700, text, display: true),
      headlineMedium: s(22, FontWeight.w600, text, display: true),
      headlineSmall: s(18, FontWeight.w600, text, display: true),
      titleLarge: s(16, FontWeight.w600, text),
      titleMedium: s(15, FontWeight.w500, text),
      titleSmall: s(14, FontWeight.w500, text),
      bodyLarge: s(15, FontWeight.w400, text),
      bodyMedium: s(14, FontWeight.w400, text),
      bodySmall: s(12.5, FontWeight.w400, muted),
      labelLarge: s(13, FontWeight.w600, text),
      labelMedium: s(12, FontWeight.w500, muted),
      labelSmall: s(10.5, FontWeight.w600, muted),
    );
  }

  static final lightTextTheme = build(dark: false);
  static final darkTextTheme = build(dark: true);
}
