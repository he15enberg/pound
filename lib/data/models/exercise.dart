import 'package:drift/drift.dart' show Value;

import '../../core/muscles.dart';
import '../db/app_database.dart';

/// An exercise with typed muscles. Built from the seed JSON or a database row.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.gifAsset,
    required this.bodyParts,
    required this.equipments,
    required this.targetMuscles,
    required this.secondaryMuscles,
    required this.instructions,
  });

  final String id;
  final String name;
  final String gifAsset;
  final List<String> bodyParts;
  final List<String> equipments;
  final List<MuscleId> targetMuscles;
  final List<MuscleId> secondaryMuscles;
  final List<String> instructions;

  static List<MuscleId> _muscles(Iterable<String> ids) => ids.map(MuscleId.fromId).whereType<MuscleId>().toList();

  /// From the bundled `assets/data/exercises.json` (see web/scripts/normalize-exercisedb.mjs).
  factory Exercise.fromSeedJson(Map<String, dynamic> json) {
    List<String> strings(String key) => (json[key] as List).cast<String>();
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      gifAsset: json['gifAsset'] as String,
      bodyParts: strings('bodyParts'),
      equipments: strings('equipments'),
      targetMuscles: _muscles(strings('targetMuscles')),
      secondaryMuscles: _muscles(strings('secondaryMuscles')),
      instructions: strings('instructions'),
    );
  }

  factory Exercise.fromRow(ExerciseRow r) => Exercise(
    id: r.id,
    name: r.name,
    gifAsset: r.gifAsset,
    bodyParts: r.bodyParts,
    equipments: r.equipments,
    targetMuscles: _muscles(r.targetMuscles),
    secondaryMuscles: _muscles(r.secondaryMuscles),
    instructions: r.instructions,
  );

  ExercisesCompanion toCompanion() => ExercisesCompanion(
    id: Value(id),
    name: Value(name),
    gifAsset: Value(gifAsset),
    bodyParts: Value(bodyParts),
    equipments: Value(equipments),
    targetMuscles: Value(targetMuscles.map((m) => m.id).toList()),
    secondaryMuscles: Value(secondaryMuscles.map((m) => m.id).toList()),
    instructions: Value(instructions),
  );
}
