import 'package:flutter/material.dart';

import '../../core/theme/p_tokens.dart';
import '../constants/constants.dart';
import 'widget_themes/appbar_theme.dart';
import 'widget_themes/button_themes.dart';
import 'widget_themes/navigation_bar_theme.dart';
import 'widget_themes/selection_themes.dart';
import 'widget_themes/surface_themes.dart';
import 'widget_themes/text_field_theme.dart';
import 'widget_themes/text_theme.dart';

/// Light & dark [ThemeData] for the "Mono Pro" look.
///
/// Every widget theme is built from the same [PColors] tokens, so light and dark can't drift apart.
/// Screens read colours via `context.p`, numbers via `PType`.
class AppTheme {
  AppTheme._();

  static final ThemeData lightTheme = _build(PColors.light, dark: false);
  static final ThemeData darkTheme = _build(PColors.dark, dark: true);

  static ThemeData _build(PColors p, {required bool dark}) {
    final scheme = ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: p.inverse,
      onPrimary: p.onInverse,
      secondary: p.text,
      onSecondary: p.bg,
      tertiary: p.done,
      onTertiary: p.onDone,
      error: p.danger,
      onError: Colors.white,
      surface: p.bg,
      onSurface: p.text,
      onSurfaceVariant: p.textMuted,
      surfaceContainerLowest: p.bg,
      surfaceContainerLow: p.surface1,
      surfaceContainer: p.surface1,
      surfaceContainerHigh: p.surface2,
      surfaceContainerHighest: p.surface3,
      outline: p.borderStrong,
      outlineVariant: p.border,
      inverseSurface: p.inverse,
      onInverseSurface: p.onInverse,
      scrim: p.scrim,
      shadow: Colors.black,
      surfaceTint: Colors.transparent,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      fontFamily: AppConstants.fontFamily,
      extensions: [p],
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      disabledColor: p.textFaint,
      splashFactory: InkSparkle.splashFactory,
      highlightColor: p.text.withValues(alpha: 0.04),
      splashColor: p.text.withValues(alpha: 0.06),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.text,
        selectionColor: p.text.withValues(alpha: 0.18),
        selectionHandleColor: p.text,
      ),
      textTheme: PTextTheme.build(p),
      appBarTheme: PAppBarTheme.build(p, dark: dark),
      navigationBarTheme: PNavigationBarTheme.build(p),
      elevatedButtonTheme: PButtonThemes.elevated(p),
      filledButtonTheme: PButtonThemes.filled(p),
      outlinedButtonTheme: PButtonThemes.outlined(p),
      textButtonTheme: PButtonThemes.text(p),
      iconButtonTheme: PButtonThemes.icon(p),
      inputDecorationTheme: PTextFieldTheme.build(p),
      checkboxTheme: PSelectionThemes.checkbox(p),
      switchTheme: PSelectionThemes.switchTheme(p),
      radioTheme: PSelectionThemes.radio(p),
      chipTheme: PSelectionThemes.chip(p),
      segmentedButtonTheme: PSelectionThemes.segmented(p),
      bottomSheetTheme: PSurfaceThemes.bottomSheet(p),
      dialogTheme: PSurfaceThemes.dialog(p),
      cardTheme: PSurfaceThemes.card(p),
      dividerTheme: PSurfaceThemes.divider(p),
      listTileTheme: PSurfaceThemes.listTile(p),
      progressIndicatorTheme: PSurfaceThemes.progress(p),
      tooltipTheme: PSurfaceThemes.tooltip(p),
      snackBarTheme: PSurfaceThemes.snackBar(p),
    );
  }
}
