import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';

/// UPPERCASE mono micro label: "SET", "KG", "THIS WEEK".
class PLabel extends StatelessWidget {
  const PLabel(this.text, {super.key, this.color});

  final String text;

  /// Defaults to muted text.
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: PType.label.copyWith(color: color ?? context.p.textMuted));
}
