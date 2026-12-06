import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class PBottomSheetTheme {
  PBottomSheetTheme._();

  static BottomSheetThemeData build({required bool dark}) {
    final bg = dark ? AppColors.darkSurface : AppColors.lightSurface;
    return BottomSheetThemeData(
      showDragHandle: true,
      backgroundColor: bg,
      modalBackgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: dark ? AppColors.darkerGrey : AppColors.grey,
      constraints: const BoxConstraints(minWidth: double.infinity),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    );
  }
}
