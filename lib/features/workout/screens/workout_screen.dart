import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/p_empty_state.dart';
import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../data/models/workout_math.dart';
import '../../../utils/formatters/formatters.dart';
import '../controllers/workout_controller.dart';
import '../widgets/rest_bar.dart';
import '../widgets/workout_exercise_card.dart';

/// Logging screen: clock, rest bar, exercises with their sets.
class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  static const route = '/workout';

  @override
  Widget build(BuildContext context) {
    final c = WorkoutController.instance;
    final p = context.p;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final w = c.workout.value;
          if (w == null) return const SizedBox.shrink();
          final unit = c.unit;
          final volume = WorkoutMath.volume(w.allSets);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(PSpacing.xs, PSpacing.xs, PSpacing.page, 0),
                child: Row(
                  children: [
                    IconButton(onPressed: Get.back, icon: const Icon(Iconsax.arrow_down_1), tooltip: 'Minimise'),
                    const Spacer(),
                    PButton(label: 'Finish', compact: true, onPressed: c.finish),
                  ],
                ),
              ),
              // header
              Padding(
                padding: const EdgeInsets.fromLTRB(PSpacing.page, PSpacing.sm, PSpacing.page, PSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PLabel('${w.name} · started ${DateFormat.Hm().format(w.startedAt)}'),
                    const SizedBox(height: PSpacing.sm),
                    Text(Formatters.clock(c.elapsed.inSeconds), style: PType.numXL.copyWith(color: p.text)),
                    const SizedBox(height: PSpacing.sm),
                    PLabel('${w.completedSets}/${w.totalSets} sets · ${Formatters.volume(volume, unit)}'),
                  ],
                ),
              ),
              const RestBar(),
              Expanded(
                child: w.exercises.isEmpty
                    ? PEmptyState(
                        icon: Iconsax.add_circle,
                        title: 'Empty workout',
                        message: 'Add the exercises you want to do.',
                        action: PButton(label: 'Add exercises', icon: Iconsax.add, onPressed: c.addExercises),
                      )
                    : ListView(
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(
                          PSpacing.page,
                          0,
                          PSpacing.page,
                          PSpacing.section + MediaQuery.paddingOf(context).bottom,
                        ),
                        children: [
                          for (final (i, e) in w.exercises.indexed)
                            WorkoutExerciseCard(key: ValueKey(e.id), exercise: e, index: i, count: w.exercises.length),
                          const SizedBox(height: PSpacing.xs),
                          PButton(
                            label: 'Add exercise',
                            icon: Iconsax.add,
                            kind: PButtonKind.secondary,
                            expand: true,
                            onPressed: c.addExercises,
                          ),
                          const SizedBox(height: PSpacing.sm),
                          PButton(
                            label: 'Discard workout',
                            kind: PButtonKind.ghost,
                            expand: true,
                            onPressed: c.discard,
                          ),
                        ],
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
