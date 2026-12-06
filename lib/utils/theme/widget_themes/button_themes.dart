import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/constants.dart';
import '../../constants/sizes.dart';

/// Elevated, filled, outlined and text buttons in the app's colours and font.
class PButtonThemes {
  PButtonThemes._();

  static const _label = TextStyle(fontFamily: AppConstants.fontFamily, fontSize: 15, fontWeight: FontWeight.w600);

  static Color _primary(bool dark) => dark ? AppColors.primary : AppColors.primaryDeep;

  static final _shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.buttonRadius));

  static ElevatedButtonThemeData elevated({required bool dark}) => ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      foregroundColor: AppColors.onPrimary,
      backgroundColor: _primary(dark),
      disabledForegroundColor: AppColors.darkGrey,
      disabledBackgroundColor: dark ? AppColors.darkerGrey : AppColors.buttonDisabled,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.buttonHeight, horizontal: 20),
      textStyle: _label,
      shape: _shape,
    ),
  );

  static FilledButtonThemeData filled({required bool dark}) => FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: _primary(dark),
      foregroundColor: AppColors.onPrimary,
      disabledBackgroundColor: dark ? AppColors.darkerGrey : AppColors.buttonDisabled,
      disabledForegroundColor: AppColors.darkGrey,
      textStyle: _label,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    ),
  );

  static OutlinedButtonThemeData outlined({required bool dark}) => OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      elevation: 0,
      foregroundColor: dark ? AppColors.darkText : AppColors.lightText,
      side: BorderSide(color: dark ? AppColors.darkerGrey : AppColors.grey),
      textStyle: _label,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.buttonHeight, horizontal: 20),
      shape: _shape,
    ),
  );

  static TextButtonThemeData text({required bool dark}) => TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: _primary(dark),
      textStyle: _label.copyWith(fontSize: 14),
      shape: const StadiumBorder(),
    ),
  );
}
