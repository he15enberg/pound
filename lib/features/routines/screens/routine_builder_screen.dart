import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pound/data/local/models/exercise.dart';
import 'package:pound/data/local/repositories/exercise_repository.dart';
import 'package:pound/features/routines/controllers/routines_controller.dart';

class RoutineBuilderScreen extends StatefulWidget {
  const RoutineBuilderScreen({super.key});

  @override
  State<RoutineBuilderScreen> createState() => _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState extends State<RoutineBuilderScreen> {
  final _nameController = TextEditingController();
  final _selected = <String>{};
  List<Exercise> _exercises = [];

  @override
  void initState() {
    super.initState();
    Get.find<ExerciseRepository>().all().then((all) => setState(() => _exercises = all));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New routine'),
        actions: [
          TextButton(
            onPressed: _selected.isEmpty || _nameController.text.trim().isEmpty
                ? null
                : () async {
                    await Get.find<RoutinesController>().create(
                      _nameController.text.trim(),
                      _selected.toList(),
                    );
                    if (context.mounted) Navigator.of(context).pop();
                  },
            child: const Text('Save'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _nameController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(hintText: 'Routine name (e.g. Push Day A)'),
            ),
          ),
          Expanded(
            child: _exercises.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _exercises.length,
                    itemBuilder: (context, index) {
                      final exercise = _exercises[index];
                      final checked = _selected.contains(exercise.id);
                      return CheckboxListTile(
                        value: checked,
                        title: Text(exercise.name),
                        onChanged: (_) => setState(() {
                          checked ? _selected.remove(exercise.id) : _selected.add(exercise.id);
                        }),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
