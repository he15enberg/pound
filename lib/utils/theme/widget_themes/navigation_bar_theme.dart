import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import '../../constants/constants.dart';

/// Bottom tabs: no coloured pill. Selected = full-strength text colour, others muted.
/// The small bar above the selected tab is drawn by NavigationMenu.
class PNavigationBarTheme {
  PNavigationBarTheme._();

  static NavigationBarThemeData build(PColors p) {
    bool on(Set<WidgetState> s) => s.contains(WidgetState.selected);
    return NavigationBarThemeData(
      height: 68,
      elevation: 0,
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: on(s) ? p.text : p.textFaint, size: 22)),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: AppConstants.fontFamily,
          fontSize: 11,
          fontWeight: on(s) ? FontWeight.w600 : FontWeight.w500,
          color: on(s) ? p.text : p.textFaint,
        ),
      ),
    );
  }
}
