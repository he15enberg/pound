import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/p_section_card.dart';
import '../../../common/widgets/text/p_tag.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../data/models/routine_summary.dart';
import '../../../utils/formatters/formatters.dart';

/// A routine in the library: name, counts, muscles and the days it's planned on.
class RoutineCard extends StatelessWidget {
  const RoutineCard({super.key, required this.routine, required this.days, required this.onTap});

  final RoutineSummary routine;

  /// Weekdays it's planned on.
  final List<int> days;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final muscles = Formatters.shortList(routine.muscles.map((m) => m.label).toList(), max: 3);
    return PSectionCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(routine.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleLarge),
              ),
              Icon(Iconsax.edit_2, size: 16, color: p.textFaint),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${routine.exerciseCount} EX · ${routine.setCount} SETS · ~${routine.estimatedMinutes} MIN',
            style: PType.label.copyWith(color: p.textMuted),
          ),
          if (muscles.isNotEmpty) ...[const SizedBox(height: PSpacing.sm), Text(muscles, style: text.bodySmall)],
          const SizedBox(height: PSpacing.md),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: days.isEmpty
                ? [PTag('Not planned', color: p.textFaint)]
                : [for (final d in days) PTag(Formatters.weekdayShort(d), solid: true)],
          ),
        ],
      ),
    );
  }
}
