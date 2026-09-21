import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pound/common/widgets/chips/muscle_chip.dart';
import 'package:pound/data/local/models/exercise.dart';
import 'package:pound/data/local/repositories/exercise_repository.dart';
import 'package:pound/features/visualizer/screens/visualizer_screen.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final String exerciseId;
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  Exercise? _exercise;

  @override
  void initState() {
    super.initState();
    Get.find<ExerciseRepository>().byId(widget.exerciseId).then((e) {
      if (mounted) setState(() => _exercise = e);
    });
  }

  @override
  Widget build(BuildContext context) {
    final exercise = _exercise;
    if (exercise == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: Text(exercise.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AspectRatio(
              aspectRatio: 1,
              child: Image.asset(exercise.gifAsset, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              for (final m in exercise.targetMuscles) MuscleChip(muscle: m, isPrimary: true),
              for (final m in exercise.secondaryMuscles) MuscleChip(muscle: m, isPrimary: false),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Get.to(() => VisualizerScreen(
                  primaryMuscles: exercise.targetMuscles,
                  secondaryMuscles: exercise.secondaryMuscles,
                  title: exercise.name,
                )),
            icon: const Icon(Icons.view_in_ar_outlined),
            label: const Text('View on body'),
          ),
          const SizedBox(height: 24),
          Text('Instructions', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          for (final (i, step) in exercise.instructions.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('${i + 1}. $step', style: Theme.of(context).textTheme.bodyMedium),
            ),
        ],
      ),
    );
  }
}
