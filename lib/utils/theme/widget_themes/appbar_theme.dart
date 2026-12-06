import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/p_tokens.dart';
import '../../constants/constants.dart';

class PAppBarTheme {
  PAppBarTheme._();

  static AppBarTheme build(PColors p, {required bool dark}) => AppBarTheme(
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    backgroundColor: p.bg,
    surfaceTintColor: Colors.transparent,
    foregroundColor: p.text,
    iconTheme: IconThemeData(color: p.text, size: 22),
    actionsIconTheme: IconThemeData(color: p.text, size: 22),
    systemOverlayStyle: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: p.bg,
      systemNavigationBarDividerColor: p.border,
    ),
    titleTextStyle: TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      color: p.text,
    ),
  );
}
