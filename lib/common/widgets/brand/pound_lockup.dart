import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import '../../../utils/constants/constants.dart';
import 'pound_mark.dart';

/// Mark + "pound" wordmark (Geist 700, tracking −4 %).
class PoundLockup extends StatelessWidget {
  const PoundLockup({super.key, this.height = 32});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PoundMark(size: height),
        SizedBox(width: height * 0.3),
        Text('pound', style: PoundLockup.wordStyle(context, height * 0.72)),
      ],
    );
  }

  static TextStyle wordStyle(BuildContext context, double fontSize) => TextStyle(
    fontFamily: AppConstants.fontFamily,
    fontWeight: FontWeight.w700,
    fontSize: fontSize,
    letterSpacing: -0.04 * fontSize,
    color: context.p.text,
    height: 1,
  );
}
