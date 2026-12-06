import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/text/p_tag.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../utils/formatters/formatters.dart';
import '../controllers/plan_controller.dart';

/// One weekday in the plan list: day + date, the routine (or Rest), and a chevron.
class PlanDayRow extends StatelessWidget {
  const PlanDayRow({super.key, required this.day, required this.onTap});

  final PlanDay day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final r = day.routine;
    final dim = day.isPast && !day.isToday;
    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: dim ? 0.55 : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: PSpacing.lg, vertical: 14),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.weekdayShort(day.weekday).toUpperCase(),
                      style: PType.label.copyWith(color: day.isToday ? p.text : p.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${day.date.day}',
                      style: PType.numM.copyWith(color: day.isToday ? p.text : p.textFaint, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(width: 2, height: 34, color: day.done ? p.done : (r == null ? p.border : p.text)),
              const SizedBox(width: PSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r?.name ?? 'Rest',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium!.copyWith(color: r == null ? p.textMuted : p.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      r?.subtitle ?? 'Recover. Tap to plan a workout.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall!.copyWith(color: r == null ? p.textFaint : p.textMuted),
                    ),
                  ],
                ),
              ),
              if (day.done) ...[
                PTag('Done', color: p.done),
                const SizedBox(width: PSpacing.sm),
              ] else if (day.missed) ...[
                PTag('Missed', color: p.danger),
                const SizedBox(width: PSpacing.sm),
              ] else if (day.isToday) ...[
                const PTag('Today', solid: true),
                const SizedBox(width: PSpacing.sm),
              ],
              Icon(Iconsax.arrow_right_3, size: 16, color: p.textFaint),
            ],
          ),
        ),
      ),
    );
  }
}
