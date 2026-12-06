import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/colors.dart';
import '../../constants/constants.dart';
import '../../constants/sizes.dart';

class PAppBarTheme {
  PAppBarTheme._();

  static AppBarTheme build({required bool dark}) {
    final fg = dark ? AppColors.darkText : AppColors.lightText;
    return AppBarTheme(
      elevation: 0,
      centerTitle: false,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: fg,
      systemOverlayStyle: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
      ),
      iconTheme: IconThemeData(color: fg, size: AppSizes.iconMd),
      actionsIconTheme: IconThemeData(color: fg, size: AppSizes.iconMd),
      titleTextStyle: TextStyle(
        fontFamily: AppConstants.displayFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: fg,
      ),
    );
  }
}
