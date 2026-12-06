import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';

/// Small mono pill: "MON", "TODAY", "ADDED". [solid] fills it with the inverse colour.
class PTag extends StatelessWidget {
  const PTag(this.text, {super.key, this.solid = false, this.color});

  final String text;
  final bool solid;

  /// Outline + text colour for a non-solid tag (e.g. done green). Defaults to muted.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final fg = solid ? p.onInverse : (color ?? p.textMuted);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: solid ? p.inverse : Colors.transparent,
        borderRadius: BorderRadius.circular(PRadius.pill),
        border: Border.all(color: solid ? p.inverse : (color ?? p.borderStrong)),
      ),
      child: Text(text.toUpperCase(), style: PType.label.copyWith(color: fg, fontSize: 9.5, letterSpacing: 0.8)),
    );
  }
}
