import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';

/// A mono number with an optional small unit after it: "12.4 k", "2 / 4", "32:14".
class PNumber extends StatelessWidget {
  const PNumber(this.value, {super.key, this.unit, this.style, this.color});

  final String value;
  final String? unit;

  /// Defaults to [PType.numL].
  final TextStyle? style;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final base = (style ?? PType.numL).copyWith(color: color ?? p.text);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: value),
          if (unit != null)
            TextSpan(
              text: ' $unit',
              style: TextStyle(fontSize: (base.fontSize ?? 24) * 0.5, color: p.textMuted, letterSpacing: 0),
            ),
        ],
      ),
      style: base,
    );
  }
}
