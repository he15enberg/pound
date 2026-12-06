import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/sizes.dart';

class PTextFieldTheme {
  PTextFieldTheme._();

  static InputDecorationTheme build({required bool dark}) {
    final text = dark ? AppColors.darkText : AppColors.lightText;
    final muted = dark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final line = dark ? AppColors.darkerGrey : AppColors.grey;
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.inputFieldRadius),
      borderSide: BorderSide(width: w, color: c),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: dark ? AppColors.darkSurface : AppColors.lightSurface,
      errorMaxLines: 3,
      prefixIconColor: muted,
      suffixIconColor: muted,
      labelStyle: TextStyle(fontSize: AppSizes.fontSizeMd, color: muted),
      hintStyle: TextStyle(fontSize: AppSizes.fontSizeSm, color: muted),
      floatingLabelStyle: TextStyle(color: text.withValues(alpha: 0.8)),
      border: border(line),
      enabledBorder: border(line),
      focusedBorder: border(dark ? AppColors.primary : AppColors.primaryDeep, 1.5),
      errorBorder: border(AppColors.warning),
      focusedErrorBorder: border(AppColors.warning, 2),
    );
  }
}
