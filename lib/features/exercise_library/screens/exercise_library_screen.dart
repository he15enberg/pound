import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pound/common/widgets/chips/muscle_chip.dart';
import 'package:pound/features/exercise_library/controllers/exercise_library_controller.dart';
import 'package:pound/features/exercise_library/screens/exercise_detail_screen.dart';

class ExerciseLibraryScreen extends StatelessWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ExerciseLibraryController());

    return Scaffold(
      appBar: AppBar(title: const Text('Body')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: controller.search,
              decoration: const InputDecoration(
                hintText: 'Search exercises…',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final exercises = controller.exercises;
              if (exercises.isEmpty) {
                return const Center(child: Text('No exercises match.'));
              }
              return ListView.separated(
                itemCount: exercises.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final exercise = exercises[index];
                  return ListTile(
                    title: Text(exercise.name),
                    subtitle: Wrap(
                      spacing: 12,
                      children: [
                        for (final m in exercise.targetMuscles)
                          MuscleChip(muscle: m, isPrimary: true),
                        for (final m in exercise.secondaryMuscles)
                          MuscleChip(muscle: m, isPrimary: false),
                      ],
                    ),
                    onTap: () => Get.to(() => ExerciseDetailScreen(exerciseId: exercise.id)),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
