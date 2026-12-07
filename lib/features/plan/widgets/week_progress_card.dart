import 'package:flutter/material.dart';

import '../../../common/widgets/p_section_card.dart';
import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../utils/formatters/formatters.dart';
import '../controllers/plan_controller.dart';

/// "2 / 6 done" with a progress ring and what's next.
class WeekProgressCard extends StatelessWidget {
  const WeekProgressCard({super.key, required this.done, required this.planned, required this.next});

  final int done;
  final int planned;
  final PlanDay? next;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final ratio = planned == 0 ? 0.0 : (done / planned).clamp(0.0, 1.0);
    final complete = planned > 0 && done >= planned;

    final String nextLine;
    if (planned == 0) {
      nextLine = 'Put routines on your training days';
    } else if (complete) {
      nextLine = 'Week complete. Enjoy the rest.';
    } else if (next == null) {
      nextLine = 'No more workouts planned this week';
    } else {
      final when = next!.isToday
          ? 'Today'
          : next!.weekday == DateTime.now().weekday % 7 + 1
          ? 'Tomorrow'
          : Formatters.weekdayLong(next!.weekday);
      nextLine = 'Next: ${next!.routine!.name} · $when';
    }

    return PSectionCard(
      padding: const EdgeInsets.all(PSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PLabel('This week'),
                const SizedBox(height: PSpacing.sm),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$done',
                        style: PType.numXL.copyWith(fontSize: 40, color: complete ? p.done : p.text),
                      ),
                      TextSpan(
                        text: ' / $planned',
                        style: PType.numL.copyWith(color: p.textMuted),
                      ),
                      TextSpan(text: '  done', style: text.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(height: PSpacing.sm),
                Text(nextLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: PSpacing.lg),
          SizedBox.square(
            dimension: 64,
            child: Stack(
              fit: StackFit.expand,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: ratio),
                  duration: const Duration(milliseconds: 600),
                  curve: PMotion.curve,
                  builder: (_, v, _) => CircularProgressIndicator(
                    value: v,
                    strokeWidth: 6,
                    strokeCap: StrokeCap.round,
                    color: p.done,
                    backgroundColor: p.surface3,
                  ),
                ),
                Center(
                  child: Text(
                    '${(ratio * 100).round()}%',
                    style: PType.numS.copyWith(color: p.text, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
