import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/loaders.dart';
import '../../../common/widgets/p_empty_state.dart';
import '../../../common/widgets/p_section_card.dart';
import '../../../common/widgets/p_week_strip.dart';
import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../data/models/routine_summary.dart';
import '../../../navigation_menu.dart';
import '../../../utils/formatters/formatters.dart';
import '../../../utils/helpers/helper_functions.dart';
import '../../plan/controllers/plan_controller.dart';

/// This week at a glance and today's planned workout.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PlanController.instance;
    final now = DateTime.now();
    return Scaffold(
      appBar: PAppBar(
        title: 'Today',
        overline: '${DateFormat('EEE · d MMM').format(now)} · week ${HelperFunctions.isoWeek(now)}',
      ),
      body: Obx(() {
        final days = c.days;
        final today = c.today;
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: PSpacing.page, vertical: PSpacing.sm),
          children: [
            PWeekStrip(
              days: [for (final d in days) d.routine == null ? PDayState.rest : PDayState.planned],
              today: now.weekday,
              dates: [for (final d in days) d.date.day],
              onTap: (weekday) => c.openDay(weekday),
            ),
            const SizedBox(height: PSpacing.lg),
            if (today.routine != null)
              _TodayWorkoutCard(routine: today.routine!, weekday: today.weekday)
            else
              PSectionCard(
                child: PEmptyState(
                  icon: Iconsax.moon,
                  overline: 'Rest day',
                  title: c.routines.isEmpty ? 'Plan your week' : 'Nothing planned today',
                  message: c.routines.isEmpty
                      ? 'Create a routine and put it on the days you train.'
                      : 'Recover, or pick a routine for today.',
                  action: PButton(
                    label: c.routines.isEmpty ? 'Create routine' : 'Plan today',
                    icon: Iconsax.add,
                    onPressed: () =>
                        c.routines.isEmpty ? NavigationController.instance.select(1) : c.openDay(now.weekday),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _TodayWorkoutCard extends StatelessWidget {
  const _TodayWorkoutCard({required this.routine, required this.weekday});

  final RoutineSummary routine;
  final int weekday;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final names = routine.exerciseNames;
    return PSectionCard(
      padding: const EdgeInsets.all(PSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PLabel('Planned · ${Formatters.weekdayLong(weekday)}'),
          const SizedBox(height: PSpacing.sm),
          Text(routine.name, style: text.headlineMedium),
          const SizedBox(height: PSpacing.xs),
          Text(
            [
              routine.subtitle,
              if (routine.muscles.isNotEmpty) Formatters.shortList(routine.muscles.map((m) => m.label).toList()),
            ].join(' · '),
            style: text.bodySmall,
          ),
          const SizedBox(height: PSpacing.lg),
          Divider(height: 1, color: p.border),
          for (final (i, n) in names.take(4).indexed) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                children: [
                  SizedBox(
                    width: 26,
                    child: Text('${i + 1}'.padLeft(2, '0'), style: PType.numS.copyWith(color: p.textFaint)),
                  ),
                  Expanded(
                    child: Text(
                      Formatters.titleCase(n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: p.border),
          ],
          if (names.length > 4)
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Text('+${names.length - 4} more', style: text.bodySmall),
            ),
          const SizedBox(height: PSpacing.xl),
          PButton(
            label: 'Start workout',
            icon: Iconsax.play,
            expand: true,
            onPressed: () => PLoaders.toast('Workout logging is coming next'),
          ),
          const SizedBox(height: PSpacing.xs),
          PButton(
            label: 'Edit routine',
            kind: PButtonKind.ghost,
            expand: true,
            onPressed: () => PlanController.instance.editRoutine(routine.id),
          ),
        ],
      ),
    );
  }
}
