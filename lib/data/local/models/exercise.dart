import 'dart:convert';
import 'package:pound/utils/constants/muscles.dart';

class Exercise {
  final String id;
  final String name;
  final String gifAsset;
  final List<String> bodyParts;
  final List<String> equipments;
  final List<MuscleId> targetMuscles;
  final List<MuscleId> secondaryMuscles;
  final List<String> instructions;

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

  /// From the bundled `assets/data/exercises.json` (see
  /// web/scripts/normalize-exercisedb.mjs for how it was produced).
  factory Exercise.fromSeedJson(Map<String, dynamic> json) {
    List<MuscleId> muscles(String key) => (json[key] as List)
        .cast<String>()
        .map(MuscleId.fromId)
        .whereType<MuscleId>()
        .toList();

    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      gifAsset: json['gifAsset'] as String,
      bodyParts: (json['bodyParts'] as List).cast<String>(),
      equipments: (json['equipments'] as List).cast<String>(),
      targetMuscles: muscles('targetMuscles'),
      secondaryMuscles: muscles('secondaryMuscles'),
      instructions: (json['instructions'] as List).cast<String>(),
    );
  }

  /// Sqlite row <-> object. Lists are stored as JSON-encoded TEXT columns —
  /// this is a single-user local app, a join-table per list isn't worth the
  /// complexity it would add.
  factory Exercise.fromMap(Map<String, Object?> map) {
    List<String> strings(String col) =>
        (jsonDecode(map[col] as String) as List).cast<String>();
    List<MuscleId> muscles(String col) =>
        strings(col).map(MuscleId.fromId).whereType<MuscleId>().toList();

    return Exercise(
      id: map['id'] as String,
      name: map['name'] as String,
      gifAsset: map['gif_asset'] as String,
      bodyParts: strings('body_parts'),
      equipments: strings('equipments'),
      targetMuscles: muscles('target_muscles'),
      secondaryMuscles: muscles('secondary_muscles'),
      instructions: strings('instructions'),
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'gif_asset': gifAsset,
        'body_parts': jsonEncode(bodyParts),
        'equipments': jsonEncode(equipments),
        'target_muscles': jsonEncode(targetMuscles.map((m) => m.id).toList()),
        'secondary_muscles': jsonEncode(secondaryMuscles.map((m) => m.id).toList()),
        'instructions': jsonEncode(instructions),
      };
}
