import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pound/common/widgets/chips/muscle_chip.dart';
import 'package:pound/common/widgets/timer/rest_timer_ring.dart';
import 'package:pound/features/workout_session/controllers/workout_session_controller.dart';
import 'package:pound/features/workout_session/screens/widgets/set_row.dart';
import 'package:pound/navigation_menu.dart';

class WorkoutSessionScreen extends StatelessWidget {
  final String routineName;
  final List<String> exerciseIds;
  final String? resumeSessionId;

  const WorkoutSessionScreen({
    super.key,
    required this.routineName,
    required this.exerciseIds,
    this.resumeSessionId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      WorkoutSessionController(
        routineName: routineName,
        exerciseIds: exerciseIds,
        resumeSessionId: resumeSessionId,
      ),
    );
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>().refreshActiveSession();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final confirmed = await _confirmDiscard(context);
        if (confirmed && context.mounted) {
          if (Get.isRegistered<NavigationController>()) {
            Get.find<NavigationController>().refreshActiveSession();
          }
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(routineName),
          actions: [
            TextButton(
              onPressed: () async {
                await controller.finish();
                if (Get.isRegistered<NavigationController>()) {
                  Get.find<NavigationController>().refreshActiveSession();
                }
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Finish'),
            ),
          ],
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          final exercise = controller.currentExercise;
          if (exercise == null) {
            return const Center(child: Text('No exercises in this routine.'));
          }
          final sets = controller.setsByExercise[exercise.id]!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (controller.restSecondsRemaining.value > 0) ...[
                Center(
                  child: RestTimerRing(
                    secondsRemaining: controller.restSecondsRemaining.value,
                    totalSeconds: 90,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  IconButton(
                    onPressed: controller.currentExerciseIndex.value > 0
                        ? controller.previousExercise
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(exercise.name, style: Theme.of(context).textTheme.headlineSmall),
                        Text(
                          'Exercise ${controller.currentExerciseIndex.value + 1} of ${controller.exercises.length}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: controller.currentExerciseIndex.value < controller.exercises.length - 1
                        ? controller.nextExercise
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                children: [
                  for (final m in exercise.targetMuscles) MuscleChip(muscle: m, isPrimary: true),
                  for (final m in exercise.secondaryMuscles) MuscleChip(muscle: m, isPrimary: false),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        children: [
                          const SizedBox(width: 28, child: Text('SET')),
                          const Expanded(child: Text('KG', textAlign: TextAlign.center)),
                          const Expanded(child: Text('REPS', textAlign: TextAlign.center)),
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),
                    for (final set in sets)
                      SetRow(
                        entry: set,
                        onWeightChanged: (v) =>
                            controller.updateSet(exercise.id, set.setIndex, weightKg: v),
                        onRepsChanged: (v) =>
                            controller.updateSet(exercise.id, set.setIndex, reps: v),
                        onToggleComplete: () =>
                            controller.toggleComplete(exercise.id, set.setIndex),
                      ),
                    TextButton.icon(
                      onPressed: () => controller.addSet(exercise.id),
                      icon: const Icon(Icons.add),
                      label: const Text('Add set'),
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

  Future<bool> _confirmDiscard(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave workout?'),
        content: const Text('Your progress in this session will still be saved as unfinished.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Stay')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Leave')),
        ],
      ),
    );
    return result ?? false;
  }
}
