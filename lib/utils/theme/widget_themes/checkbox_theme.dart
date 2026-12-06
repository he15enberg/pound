import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/sizes.dart';

class PCheckboxTheme {
  PCheckboxTheme._();

  static CheckboxThemeData build({required bool dark}) => CheckboxThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.xs)),
    side: BorderSide(color: dark ? AppColors.darkerGrey : AppColors.grey, width: 1.5),
    checkColor: WidgetStateProperty.all(AppColors.onPrimary),
    fillColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? AppColors.success : Colors.transparent,
    ),
  );
}
