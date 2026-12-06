import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class PSwitchTheme {
  PSwitchTheme._();

  static SwitchThemeData build({required bool dark}) {
    final primary = dark ? AppColors.primary : AppColors.primaryDeep;
    bool on(Set<WidgetState> s) => s.contains(WidgetState.selected);
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => on(s) ? AppColors.onPrimary : AppColors.darkGrey),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => on(s) ? primary : (dark ? AppColors.darkSurfaceMuted : AppColors.lightSurfaceMuted),
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => on(s) ? primary : (dark ? AppColors.darkerGrey : AppColors.grey),
      ),
    );
  }
}
