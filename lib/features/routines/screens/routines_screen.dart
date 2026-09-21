import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pound/features/routines/controllers/routines_controller.dart';
import 'package:pound/features/routines/screens/routine_builder_screen.dart';
import 'package:pound/features/workout_session/screens/workout_session_screen.dart';

class RoutinesScreen extends StatelessWidget {
  const RoutinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RoutinesController());

    return Scaffold(
      appBar: AppBar(title: const Text('Routines')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Get.to(() => const RoutineBuilderScreen());
          controller.load();
        },
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.routines.isEmpty) {
          return const Center(child: Text('No routines yet. Tap + to build one.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.routines.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final routine = controller.routines[index];
            return Card(
              child: ListTile(
                title: Text(routine.name),
                subtitle: Text('${routine.exerciseIds.length} exercises'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => controller.delete(routine.id),
                ),
                onTap: () => Get.to(() => WorkoutSessionScreen(
                      routineName: routine.name,
                      exerciseIds: routine.exerciseIds,
                    )),
              ),
            );
          },
        );
      }),
    );
  }
}
