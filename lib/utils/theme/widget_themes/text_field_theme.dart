import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';

/// Inputs: filled with surface 2, hairline border that turns to the text colour on focus.
class PTextFieldTheme {
  PTextFieldTheme._();

  static InputDecorationTheme build(PColors p) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(PRadius.sm),
      borderSide: BorderSide(color: c, width: w),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: p.surface2,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: TextStyle(color: p.textFaint, fontSize: 14),
      labelStyle: TextStyle(color: p.textMuted, fontSize: 14),
      floatingLabelStyle: TextStyle(color: p.text),
      prefixIconColor: p.textMuted,
      suffixIconColor: p.textMuted,
      errorMaxLines: 3,
      errorStyle: TextStyle(color: p.danger),
      border: b(p.border),
      enabledBorder: b(p.border),
      focusedBorder: b(p.text, 1.2),
      errorBorder: b(p.danger),
      focusedErrorBorder: b(p.danger, 1.2),
      disabledBorder: b(p.border),
    );
  }
}
