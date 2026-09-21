import 'package:flutter/material.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

class AppInputDecorationTheme {
  AppInputDecorationTheme._();

  static InputDecorationTheme build({
    required Color fill,
    required Color border,
    required Color mutedFg,
    required Color ring,
  }) {
    final radius = BorderRadius.circular(10);
    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      hintStyle: AppTextStyles.body(mutedFg),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: border)),
      enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: ring, width: 1.5)),
    );
  }
}
