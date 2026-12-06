import 'package:flutter/material.dart';

import '../../core/theme/p_tokens.dart';
import 'p_section_card.dart';
import 'text/p_label.dart';
import 'text/p_number.dart';

/// Label over a number: "THIS WEEK / 2 / 4". [highlight] colours the number green (streaks, goals met).
class PStatTile extends StatelessWidget {
  const PStatTile({super.key, required this.label, required this.value, this.unit, this.highlight = false});

  final String label;
  final String value;
  final String? unit;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return PSectionCard(
      padding: const EdgeInsets.all(PSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PLabel(label),
          const SizedBox(height: PSpacing.sm),
          PNumber(value, unit: unit, color: highlight ? context.p.done : null),
        ],
      ),
    );
  }
}
