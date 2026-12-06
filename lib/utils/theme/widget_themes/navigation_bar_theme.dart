import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/constants.dart';
import '../../constants/sizes.dart';

class PNavigationBarTheme {
  PNavigationBarTheme._();

  static NavigationBarThemeData build({required bool dark}) {
    final primary = dark ? AppColors.primary : AppColors.primaryDeep;
    final muted = dark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    bool on(Set<WidgetState> s) => s.contains(WidgetState.selected);
    return NavigationBarThemeData(
      height: AppSizes.navBarHeight,
      elevation: 0,
      backgroundColor: dark ? AppColors.darkSurface : AppColors.lightSurface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: primary.withValues(alpha: dark ? 0.18 : 0.14),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: on(s) ? primary : muted, size: 22)),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: AppConstants.fontFamily,
          fontSize: 11.5,
          fontWeight: on(s) ? FontWeight.w600 : FontWeight.w500,
          color: on(s) ? primary : muted,
        ),
      ),
    );
  }
}
