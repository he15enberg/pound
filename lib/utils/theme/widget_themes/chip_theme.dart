import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/constants.dart';

class PChipTheme {
  PChipTheme._();

  static ChipThemeData build({required bool dark}) => ChipThemeData(
    backgroundColor: dark ? AppColors.darkChip : AppColors.lightChip,
    disabledColor: (dark ? AppColors.darkerGrey : AppColors.grey).withValues(alpha: 0.4),
    selectedColor: dark ? AppColors.primary : AppColors.primaryDeep,
    side: BorderSide.none,
    shape: const StadiumBorder(),
    labelStyle: TextStyle(
      color: dark ? AppColors.darkText : AppColors.lightText,
      fontFamily: AppConstants.fontFamily,
      fontWeight: FontWeight.w500,
      fontSize: 13,
    ),
    secondaryLabelStyle: const TextStyle(color: AppColors.onPrimary, fontFamily: AppConstants.fontFamily),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    checkmarkColor: AppColors.onPrimary,
  );
}
