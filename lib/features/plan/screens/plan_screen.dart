import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/appbar/p_appbar.dart';
import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/p_empty_state.dart';
import '../../../common/widgets/p_section_card.dart';
import '../../../common/widgets/text/p_section_heading.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../utils/helpers/helper_functions.dart';
import '../../workout/controllers/workout_controller.dart';
import '../../../data/programs/programs.dart';
import '../controllers/plan_controller.dart';
import '../widgets/program_card.dart';
import '../widgets/plan_day_row.dart';
import '../widgets/routine_card.dart';

/// The weekly plan (Mon–Sun, tap a day to set its routine) and the routines library.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PlanController.instance;
    final p = context.p;
    return Scaffold(
      appBar: PAppBar(
        title: 'Plan',
        overline: 'Week ${HelperFunctions.isoWeek(DateTime.now())}',
        actions: [IconButton(onPressed: c.newRoutine, icon: const Icon(Iconsax.add), tooltip: 'New routine')],
      ),
      body: Obx(() {
        final days = c.days;
        final routines = c.routines.toList();
        final planned = c.plannedCount;
        return ListView(
          padding: const EdgeInsets.fromLTRB(PSpacing.page, 0, PSpacing.page, PSpacing.section),
          children: [
            PSectionHeading(
              title: 'This week',
              actionLabel: '$planned workout${planned == 1 ? '' : 's'} · ${7 - planned} rest',
            ),
            PSectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, d) in days.indexed) ...[
                    if (i > 0) Divider(height: 1, indent: PSpacing.lg, endIndent: PSpacing.lg, color: p.border),
                    PlanDayRow(day: d, onTap: () => c.openDay(d.weekday)),
                  ],
                ],
              ),
            ),
            PSectionHeading(title: 'Routines', actionLabel: routines.isEmpty ? null : 'New', onAction: c.newRoutine),
            if (c.loading.value)
              const SizedBox.shrink()
            else if (routines.isEmpty)
              PSectionCard(
                child: PEmptyState(
                  icon: Iconsax.element_3,
                  title: 'No routines yet',
                  message: 'Create a routine like "Push day", then put it on days of your week.',
                  action: PButton(label: 'Create routine', icon: Iconsax.add, onPressed: c.newRoutine),
                ),
              )
            else
              for (final r in routines)
                Padding(
                  padding: const EdgeInsets.only(bottom: PSpacing.sm),
                  child: RoutineCard(
                    routine: r,
                    days: c.daysFor(r.id),
                    onTap: () => c.editRoutine(r.id),
                    onStart: () => WorkoutController.instance.start(routineId: r.id),
                  ),
                ),
            const PSectionHeading(title: 'Programs'),
            for (final program in Programs.all) ProgramCard(program: program, onUse: () => c.applyProgram(program)),
          ],
        );
      }),
    );
  }
}
