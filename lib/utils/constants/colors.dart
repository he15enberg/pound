import 'package:flutter/material.dart';

/// Raw palette for the "Mono Pro" look: two grey scales (dark, light) and a few colours that carry meaning.
///
/// Screens read colours through `context.p` (core/theme/p_tokens.dart), which picks the right scale;
/// only theme files use these directly.
class AppColors {
  AppColors._();

  // ---- Dark grey scale (0 = background … 9 = text) ----
  static const Color dark0 = Color(0xFF0A0A0A); // background
  static const Color dark1 = Color(0xFF111111); // surface 1: cards
  static const Color dark2 = Color(0xFF1A1A1A); // surface 2: inputs, nested
  static const Color dark3 = Color(0xFF222222); // surface 3 / border
  static const Color dark4 = Color(0xFF2E2E2E);
  static const Color dark5 = Color(0xFF3A3A3A); // strong border
  static const Color dark6 = Color(0xFF5C5C5C); // faint text, disabled
  static const Color dark7 = Color(0xFF8F8F8F); // muted text
  static const Color dark8 = Color(0xFFBDBDBD);
  static const Color dark9 = Color(0xFFEDEDED); // text

  // ---- Light grey scale (0 = background … 9 = text) ----
  static const Color light0 = Color(0xFFFFFFFF); // background
  static const Color light1 = Color(0xFFFAFAFA); // surface 1: cards
  static const Color light2 = Color(0xFFF2F2F2); // surface 2: inputs, nested
  static const Color light3 = Color(0xFFE8E8E8); // surface 3 / border
  static const Color light4 = Color(0xFFDDDDDD);
  static const Color light5 = Color(0xFFCFCFCF); // strong border
  static const Color light6 = Color(0xFFA3A3A3); // faint text, disabled
  static const Color light7 = Color(0xFF6B6B6B); // muted text
  static const Color light8 = Color(0xFF3D3D3D);
  static const Color light9 = Color(0xFF0A0A0A); // text

  // ---- Meaning (dark / light variants) ----
  /// Completed set, completed day, streak.
  static const Color doneDark = Color(0xFF3DD68C);
  static const Color doneLight = Color(0xFF16A34A);

  /// Rest timer running.
  static const Color restDark = Color(0xFFF5A524);
  static const Color restLight = Color(0xFFC2700A);

  /// Missed day, delete, errors.
  static const Color dangerDark = Color(0xFFF0525A);
  static const Color dangerLight = Color(0xFFDC2626);

  // ---- Muscle map (data visualisation; kept apart from UI colours) ----
  static const Color musclePrimaryDark = Color(0xFFFC3657);
  static const Color muscleSecondaryDark = Color(0xFFF7A224);
  static const Color muscleInactiveDark = Color(0xFF3A3A3A);
  static const Color musclePrimaryLight = Color(0xFFD31E43);
  static const Color muscleSecondaryLight = Color(0xFFC26F00);
  static const Color muscleInactiveLight = Color(0xFFCFCFCF);
}
