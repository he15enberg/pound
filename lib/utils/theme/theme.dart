import 'package:flutter/material.dart';
import 'package:pound/utils/theme/app_colors.dart';
import 'package:pound/utils/theme/app_text_theme.dart';
import 'package:pound/utils/theme/widget_themes/card_theme.dart';
import 'package:pound/utils/theme/widget_themes/elevated_button_theme.dart';
import 'package:pound/utils/theme/widget_themes/input_decoration_theme.dart';

/// Composes ThemeData from the token files above — mirrors `theme.dart` +
/// `widget_themes/*.dart` split used in ../koin, values only ported from
/// `web/src/index.css` (dark-first design, see plans/03).
class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    const fg = AppColors.darkForeground;
    const mutedFg = AppColors.darkMutedForeground;
    const bg = AppColors.darkBackground;
    const card = AppColors.darkCard;
    const border = AppColors.darkBorder;
    const brand = AppColors.brandDark;

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      primaryColor: brand,
      fontFamily: 'InterVariable',
      colorScheme: const ColorScheme.dark(
        surface: bg,
        primary: brand,
        secondary: AppColors.darkSecondary,
        error: AppColors.darkDestructive,
        onSurface: fg,
      ),
      textTheme: AppTextStyles.build(fg: fg, mutedFg: mutedFg),
      cardTheme: AppCardTheme.build(card: card, border: border),
      elevatedButtonTheme: AppElevatedButtonTheme.dark(brand),
      outlinedButtonTheme: AppOutlinedButtonTheme.build(fg: fg, border: border),
      inputDecorationTheme: AppInputDecorationTheme.build(
        fill: AppColors.darkMuted,
        border: border,
        mutedFg: mutedFg,
        ring: brand,
      ),
      dividerColor: border,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        titleTextStyle: AppTextStyles.h3(fg),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bg,
        selectedItemColor: fg,
        unselectedItemColor: mutedFg,
      ),
    );
  }

  static ThemeData get light {
    const fg = AppColors.lightForeground;
    const mutedFg = AppColors.lightMutedForeground;
    const bg = AppColors.lightBackground;
    const card = AppColors.lightCard;
    const border = AppColors.lightBorder;
    const brand = AppColors.brandLight;

    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      primaryColor: brand,
      fontFamily: 'InterVariable',
      colorScheme: const ColorScheme.light(
        surface: bg,
        primary: brand,
        secondary: AppColors.lightSecondary,
        error: AppColors.lightDestructive,
        onSurface: fg,
      ),
      textTheme: AppTextStyles.build(fg: fg, mutedFg: mutedFg),
      cardTheme: AppCardTheme.build(card: card, border: border),
      elevatedButtonTheme: AppElevatedButtonTheme.light(brand),
      outlinedButtonTheme: AppOutlinedButtonTheme.build(fg: fg, border: border),
      inputDecorationTheme: AppInputDecorationTheme.build(
        fill: AppColors.lightMuted,
        border: border,
        mutedFg: mutedFg,
        ring: brand,
      ),
      dividerColor: border,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        titleTextStyle: AppTextStyles.h3(fg),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bg,
        selectedItemColor: fg,
        unselectedItemColor: mutedFg,
      ),
    );
  }
}
