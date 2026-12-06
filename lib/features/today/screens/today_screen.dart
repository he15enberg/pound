import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/button/p_button.dart';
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
import '../../workout/controllers/workout_controller.dart';
import '../../../data/db/app_database.dart';
import '../../../common/widgets/p_stat_tile.dart';
import '../../../common/widgets/p_progress_bar.dart';

/// This week at a glance and today's planned workout.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PlanController.instance;
    final w = WorkoutController.instance;
    final now = DateTime.now();
    return Scaffold(
      appBar: PAppBar(
        title: 'Today',
        overline: '${DateFormat('EEE · d MMM').format(now)} · week ${HelperFunctions.isoWeek(now)}',
      ),
      body: Obx(() {
        w.workout.value; // rebuild when a workout starts or ends
        final days = c.days;
        final today = c.today;
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: PSpacing.page, vertical: PSpacing.sm),
          children: [
            PWeekStrip(
              days: [for (final d in days) d.state],
              today: now.weekday,
              dates: [for (final d in days) d.date.day],
              onTap: (weekday) => c.openDay(weekday),
            ),
            const SizedBox(height: PSpacing.lg),
            if (w.isActive)
              const _ResumeCard()
            else if (today.done)
              _DoneCard(sessions: c.todaySessions)
            else if (today.routine != null)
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
                  action: Column(
                    children: [
                      PButton(
                        label: c.routines.isEmpty ? 'Create routine' : 'Plan today',
                        icon: Iconsax.add,
                        onPressed: () =>
                            c.routines.isEmpty ? NavigationController.instance.select(1) : c.openDay(now.weekday),
                      ),
                      const SizedBox(height: PSpacing.xs),
                      PButton(label: 'Start empty workout', kind: PButtonKind.ghost, onPressed: w.start),
                    ],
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
            onPressed: () => WorkoutController.instance.start(routineId: routine.id),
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

/// A workout is running: clock, progress and Resume.
class _ResumeCard extends StatelessWidget {
  const _ResumeCard();

  @override
  Widget build(BuildContext context) {
    final c = WorkoutController.instance;
    final p = context.p;
    final text = Theme.of(context).textTheme;
    return Obx(() {
      final w = c.workout.value;
      if (w == null) return const SizedBox.shrink();
      final total = w.totalSets;
      return PSectionCard(
        padding: const EdgeInsets.all(PSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: p.done, shape: BoxShape.circle),
                ),
                const SizedBox(width: PSpacing.sm),
                const PLabel('In progress'),
              ],
            ),
            const SizedBox(height: PSpacing.sm),
            Text(w.name, style: text.headlineMedium),
            const SizedBox(height: PSpacing.md),
            Text(Formatters.clock(c.elapsed.inSeconds), style: PType.numXL.copyWith(color: p.text)),
            const SizedBox(height: PSpacing.md),
            PProgressBar(value: total == 0 ? 0 : w.completedSets / total, color: p.done),
            const SizedBox(height: PSpacing.sm),
            PLabel('${w.completedSets} of $total sets'),
            const SizedBox(height: PSpacing.xl),
            PButton(label: 'Resume workout', icon: Iconsax.play, expand: true, onPressed: c.open),
          ],
        ),
      );
    });
  }
}

/// Today's workout is done: the totals, and an option to train again.
class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.sessions});

  final List<SessionRow> sessions;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final unit = WorkoutController.instance.unit;
    final s = sessions.first;
    final seconds = sessions.fold(0, (n, x) => n + (x.durationSeconds ?? 0));
    final volume = sessions.fold(0.0, (v, x) => v + (x.totalVolumeKg ?? 0));
    final sets = sessions.fold(0, (n, x) => n + (x.setCount ?? 0));
    final time = Formatters.durationParts(Duration(seconds: seconds));
    final vol = Formatters.volumeParts(volume, unit);
    return PSectionCard(
      padding: const EdgeInsets.all(PSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(color: p.done, shape: BoxShape.circle),
                child: Icon(Icons.check_rounded, size: 15, color: p.onDone),
              ),
              const SizedBox(width: PSpacing.sm),
              PLabel('Done today', color: p.done),
            ],
          ),
          const SizedBox(height: PSpacing.sm),
          Text(sessions.length == 1 ? s.name : '${sessions.length} workouts', style: text.headlineMedium),
          const SizedBox(height: PSpacing.lg),
          Row(
            children: [
              Expanded(
                child: PStatTile(label: 'Time', value: time.$1, unit: time.$2),
              ),
              const SizedBox(width: PSpacing.sm),
              Expanded(
                child: PStatTile(label: 'Volume', value: vol.$1, unit: vol.$2),
              ),
              const SizedBox(width: PSpacing.sm),
              Expanded(
                child: PStatTile(label: 'Sets', value: '$sets'),
              ),
            ],
          ),
          const SizedBox(height: PSpacing.lg),
          PButton(
            label: 'Train again',
            kind: PButtonKind.ghost,
            expand: true,
            onPressed: () => WorkoutController.instance.start(routineId: s.routineId),
          ),
        ],
      ),
    );
  }
}
