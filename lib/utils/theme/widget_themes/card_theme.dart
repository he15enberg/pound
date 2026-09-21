import 'package:flutter/material.dart';

class AppCardTheme {
  AppCardTheme._();

  static CardThemeData build({required Color card, required Color border}) => CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: border),
        ),
      );
}
