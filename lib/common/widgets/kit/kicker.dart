import 'package:flutter/material.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

/// Small-caps section label (plans/05-ui-polish-reference.md §4) — used
/// instead of a plain headline for compact section headers ("WEEKLY MUSCLE
/// VOLUME", "RECENT PRS", etc).
class Kicker extends StatelessWidget {
  final String text;
  final Color? color;

  const Kicker(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final mutedFg = color ?? Theme.of(context).hintColor;
    return Text(text.toUpperCase(), style: AppTextStyles.label(mutedFg));
  }
}
