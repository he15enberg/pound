import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import '../../constants/constants.dart';

/// Buttons: the main action is a solid pill in the inverse colour (white on dark, black on light);
/// secondary is outlined; text buttons are plain. No brand colour.
class PButtonThemes {
  PButtonThemes._();

  static const _label = TextStyle(fontFamily: AppConstants.fontFamily, fontSize: 15, fontWeight: FontWeight.w600);
  static const _size = Size(64, 48);
  static const _pad = EdgeInsets.symmetric(horizontal: 20);

  static ButtonStyle _solid(PColors p) => ButtonStyle(
    elevation: const WidgetStatePropertyAll(0),
    minimumSize: const WidgetStatePropertyAll(_size),
    padding: const WidgetStatePropertyAll(_pad),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    textStyle: const WidgetStatePropertyAll(_label),
    backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.surface3 : p.inverse),
    foregroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.disabled) ? p.textFaint : p.onInverse,
    ),
    overlayColor: WidgetStatePropertyAll(p.onInverse.withValues(alpha: 0.08)),
  );

  static ElevatedButtonThemeData elevated(PColors p) => ElevatedButtonThemeData(style: _solid(p));

  static FilledButtonThemeData filled(PColors p) => FilledButtonThemeData(style: _solid(p));

  static OutlinedButtonThemeData outlined(PColors p) => OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: _size,
      padding: _pad,
      shape: const StadiumBorder(),
      textStyle: _label,
      foregroundColor: p.text,
      disabledForegroundColor: p.textFaint,
      side: BorderSide(color: p.borderStrong),
    ),
  );

  static TextButtonThemeData text(PColors p) => TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: p.text,
      disabledForegroundColor: p.textFaint,
      textStyle: _label.copyWith(fontSize: 14),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 12),
    ),
  );

  static IconButtonThemeData icon(PColors p) => IconButtonThemeData(
    style: IconButton.styleFrom(foregroundColor: p.text, highlightColor: p.surface2),
  );
}
