import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/text/p_tag.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../utils/formatters/formatters.dart';
import '../controllers/plan_controller.dart';

/// One weekday in the week list: date tile, routine (or Rest), and a status on the right:
/// done ✓, missed, Start (today), or a chevron.
class PlanDayRow extends StatelessWidget {
  const PlanDayRow({super.key, required this.day, required this.onTap, this.onStart});

  final PlanDay day;
  final VoidCallback onTap;

  /// Shown as a Start button when it's today's planned workout.
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final r = day.routine;
    final rest = r == null;
    final dim = day.isPast && !day.isToday && !day.done;

    final Widget status;
    if (day.done) {
      status = Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(color: p.done, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: 16, color: p.onDone),
      );
    } else if (day.missed) {
      status = PTag('Missed', color: p.danger);
    } else if (day.isToday && !rest && onStart != null) {
      status = Material(
        color: p.inverse,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Iconsax.play, size: 13, color: p.onInverse),
                const SizedBox(width: 5),
                Text('Start', style: text.labelLarge!.copyWith(color: p.onInverse, fontSize: 13)),
              ],
            ),
          ),
        ),
      );
    } else {
      status = Icon(Iconsax.arrow_right_3, size: 16, color: p.textFaint);
    }

    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: dim ? 0.5 : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: PSpacing.md, vertical: 10),
          child: Row(
            children: [
              _DateTile(day: day),
              const SizedBox(width: PSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r?.name ?? 'Rest',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium!.copyWith(color: rest ? p.textMuted : p.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      rest ? 'Recovery' : '${r.exerciseCount} ex · ~${r.estimatedMinutes} min',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall!.copyWith(color: rest ? p.textFaint : p.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: PSpacing.sm),
              status,
            ],
          ),
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({required this.day});

  final PlanDay day;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final today = day.isToday;
    final fg = today ? p.onInverse : (day.routine == null ? p.textFaint : p.text);
    return Container(
      width: 46,
      height: 48,
      decoration: BoxDecoration(
        color: today ? p.inverse : p.surface2,
        borderRadius: BorderRadius.circular(PRadius.md),
        border: Border.all(color: today ? p.inverse : p.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            Formatters.weekdayShort(day.weekday).toUpperCase(),
            style: PType.label.copyWith(color: today ? p.onInverse : p.textMuted, fontSize: 9.5),
          ),
          const SizedBox(height: 3),
          Text(
            '${day.date.day}',
            style: PType.numM.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
