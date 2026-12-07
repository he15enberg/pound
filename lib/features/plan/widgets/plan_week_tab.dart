import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/text/p_section_heading.dart';
import '../../../core/theme/p_tokens.dart';
import '../../workout/controllers/workout_controller.dart';
import '../controllers/plan_controller.dart';
import 'plan_day_row.dart';
import 'week_progress_card.dart';

/// Week tab: progress for the week, then Mon–Sun in one card. Tap a day to change it.
class PlanWeekTab extends StatelessWidget {
  const PlanWeekTab({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PlanController.instance;
    final p = context.p;
    return Obx(() {
      final days = c.days;
      return ListView(
        padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.lg, PSpacing.page, PSpacing.section),
        children: [
          WeekProgressCard(done: c.doneCount, planned: c.plannedCount, next: c.nextUp),
          const PSectionHeading(title: 'Mon – Sun', actionLabel: 'Tap a day to change it'),
          Container(
            decoration: BoxDecoration(
              color: p.surface1,
              borderRadius: PRadius.card,
              border: Border.all(color: p.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, d) in days.indexed) ...[
                  if (i > 0) Divider(height: 1, indent: 70, color: p.border),
                  PlanDayRow(
                    day: d,
                    onTap: () => c.openDay(d.weekday),
                    onStart: d.routine == null
                        ? null
                        : () => WorkoutController.instance.start(routineId: d.routine!.id),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    });
  }
}
