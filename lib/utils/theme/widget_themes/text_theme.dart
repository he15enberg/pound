import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import '../../constants/constants.dart';

/// Text theme: Geist throughout, tight tracking on large sizes. Numbers use PType (Geist Mono).
class PTextTheme {
  PTextTheme._();

  static TextTheme build(PColors p) {
    TextStyle s(double size, FontWeight w, {Color? color, double track = 0, double height = 1.3}) => TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: size,
      fontWeight: w,
      color: color ?? p.text,
      letterSpacing: track,
      height: height,
    );
    return TextTheme(
      displayLarge: s(48, FontWeight.w600, track: -1.9, height: 1.05),
      displayMedium: s(40, FontWeight.w600, track: -1.5, height: 1.05),
      displaySmall: s(34, FontWeight.w600, track: -1.2, height: 1.1),
      headlineLarge: s(30, FontWeight.w600, track: -0.9, height: 1.1),
      headlineMedium: s(26, FontWeight.w600, track: -0.7, height: 1.1),
      headlineSmall: s(20, FontWeight.w600, track: -0.4, height: 1.2),
      titleLarge: s(17, FontWeight.w600, track: -0.2),
      titleMedium: s(15, FontWeight.w600, track: -0.1),
      titleSmall: s(14, FontWeight.w500),
      bodyLarge: s(15, FontWeight.w400, height: 1.45),
      bodyMedium: s(14, FontWeight.w400, height: 1.45),
      bodySmall: s(13, FontWeight.w400, color: p.textMuted, height: 1.4),
      labelLarge: s(14, FontWeight.w600),
      labelMedium: s(12.5, FontWeight.w500, color: p.textMuted),
      labelSmall: s(11, FontWeight.w500, color: p.textMuted, track: 0.2),
    );
  }
}
