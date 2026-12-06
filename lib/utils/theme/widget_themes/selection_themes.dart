import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import '../../constants/constants.dart';

/// Checkbox, switch, radio, chips and segmented buttons.
/// Checked set = green; every other "on" state = the inverse colour (white on dark, black on light).
class PSelectionThemes {
  PSelectionThemes._();

  static bool _on(Set<WidgetState> s) => s.contains(WidgetState.selected);

  static CheckboxThemeData checkbox(PColors p) => CheckboxThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    side: BorderSide(color: p.borderStrong, width: 1.5),
    checkColor: WidgetStatePropertyAll(p.onDone),
    fillColor: WidgetStateProperty.resolveWith((s) => _on(s) ? p.done : Colors.transparent),
  );

  static SwitchThemeData switchTheme(PColors p) => SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((s) => _on(s) ? p.onInverse : p.textMuted),
    trackColor: WidgetStateProperty.resolveWith((s) => _on(s) ? p.inverse : p.surface2),
    trackOutlineColor: WidgetStateProperty.resolveWith((s) => _on(s) ? p.inverse : p.borderStrong),
    trackOutlineWidth: const WidgetStatePropertyAll(1),
  );

  static RadioThemeData radio(PColors p) =>
      RadioThemeData(fillColor: WidgetStateProperty.resolveWith((s) => _on(s) ? p.inverse : p.borderStrong));

  static ChipThemeData chip(PColors p) => ChipThemeData(
    backgroundColor: p.surface2,
    selectedColor: p.inverse,
    disabledColor: p.surface1,
    side: BorderSide(color: p.border),
    shape: const StadiumBorder(),
    showCheckmark: false,
    labelStyle: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: p.text,
    ),
    secondaryLabelStyle: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: p.onInverse,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
  );

  static SegmentedButtonThemeData segmented(PColors p) => SegmentedButtonThemeData(
    style: ButtonStyle(
      visualDensity: VisualDensity.standard,
      minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
      side: WidgetStatePropertyAll(BorderSide(color: p.border)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(PRadius.md))),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontFamily: AppConstants.fontFamily, fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((s) => _on(s) ? p.inverse : p.surface2),
      foregroundColor: WidgetStateProperty.resolveWith((s) => _on(s) ? p.onInverse : p.textMuted),
      overlayColor: WidgetStatePropertyAll(p.text.withValues(alpha: 0.05)),
    ),
  );
}
