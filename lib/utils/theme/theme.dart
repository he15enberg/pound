import 'package:flutter/material.dart';

import '../../core/theme/p_tokens.dart';
import '../constants/colors.dart';
import '../constants/constants.dart';
import 'widget_themes/appbar_theme.dart';
import 'widget_themes/bottom_sheet_theme.dart';
import 'widget_themes/button_themes.dart';
import 'widget_themes/checkbox_theme.dart';
import 'widget_themes/chip_theme.dart';
import 'widget_themes/navigation_bar_theme.dart';
import 'widget_themes/switch_theme.dart';
import 'widget_themes/text_field_theme.dart';
import 'widget_themes/text_theme.dart';

/// Light & dark [ThemeData]. Each widget's look lives in its own file under widget_themes/;
/// colours for screens come from the [PColors] extension (`context.p`).
class AppTheme {
  AppTheme._();

  static final ThemeData lightTheme = _build(dark: false);
  static final ThemeData darkTheme = _build(dark: true);

  static ThemeData _build({required bool dark}) {
    final tokens = dark ? PColors.dark : PColors.light;
    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      fontFamily: AppConstants.fontFamily,
      extensions: [tokens],
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: dark ? Brightness.dark : Brightness.light,
          ).copyWith(
            primary: tokens.primary,
            onPrimary: tokens.onPrimary,
            surface: tokens.surface,
            onSurface: tokens.textPrimary,
            error: tokens.error,
          ),
      primaryColor: tokens.primary,
      scaffoldBackgroundColor: tokens.background,
      disabledColor: AppColors.darkGrey,
      dividerTheme: DividerThemeData(color: tokens.divider, thickness: 1, space: 1),
      textSelectionTheme: TextSelectionThemeData(cursorColor: tokens.primary),
      textTheme: dark ? PTextTheme.darkTextTheme : PTextTheme.lightTextTheme,
      appBarTheme: PAppBarTheme.build(dark: dark),
      bottomSheetTheme: PBottomSheetTheme.build(dark: dark),
      navigationBarTheme: PNavigationBarTheme.build(dark: dark),
      elevatedButtonTheme: PButtonThemes.elevated(dark: dark),
      filledButtonTheme: PButtonThemes.filled(dark: dark),
      outlinedButtonTheme: PButtonThemes.outlined(dark: dark),
      textButtonTheme: PButtonThemes.text(dark: dark),
      checkboxTheme: PCheckboxTheme.build(dark: dark),
      chipTheme: PChipTheme.build(dark: dark),
      switchTheme: PSwitchTheme.build(dark: dark),
      inputDecorationTheme: PTextFieldTheme.build(dark: dark),
    );
  }
}
