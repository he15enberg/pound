import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pound/features/home/controllers/home_controller.dart';
import 'package:pound/features/home/screens/widgets/streak_card.dart';
import 'package:pound/features/home/screens/widgets/volume_bar.dart';
import 'package:pound/features/routines/screens/routines_screen.dart';
import 'package:pound/features/workout_session/screens/workout_session_screen.dart';
import 'package:pound/utils/theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pound')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final muscleColors = MuscleColors.of(context);
        final routine = controller.upNextRoutine.value;

        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              StreakCard(days: controller.streakDays.value),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _StatTile(value: '${controller.sessionsThisWeek.value}', label: 'This week')),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      value: '${controller.muscleVolumePercent.length}',
                      label: 'Muscles worked',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Weekly muscle volume', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              if (controller.muscleVolumePercent.isEmpty)
                Text('Log a workout to see this fill in.', style: theme.textTheme.bodySmall)
              else
                for (final entry in (controller.muscleVolumePercent.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value))))
                  VolumeBar(
                    muscle: entry.key,
                    percent: entry.value,
                    color: entry.value > 60 ? muscleColors.primary : muscleColors.secondary,
                  ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Up next', style: theme.textTheme.headlineSmall),
                  TextButton(
                    onPressed: () => Get.to(() => const RoutinesScreen()),
                    child: const Text('All routines'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (routine == null)
                OutlinedButton(
                  onPressed: () => Get.to(() => const RoutinesScreen()),
                  child: const Text('Build a routine'),
                )
              else
                Card(
                  child: ListTile(
                    title: Text(routine.name),
                    subtitle: Text('${routine.exerciseIds.length} exercises'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Get.to(() => WorkoutSessionScreen(
                          routineName: routine.name,
                          exerciseIds: routine.exerciseIds,
                        )),
                  ),
                ),
              const SizedBox(height: 16),
              if (routine != null)
                FilledButton.icon(
                  onPressed: () => Get.to(() => WorkoutSessionScreen(
                        routineName: routine.name,
                        exerciseIds: routine.exerciseIds,
                      )),
                  icon: const Icon(Icons.play_arrow),
                  label: Text('Start ${routine.name}'),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;

  const _StatTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.textTheme.headlineSmall),
          Text(label.toUpperCase(), style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}
