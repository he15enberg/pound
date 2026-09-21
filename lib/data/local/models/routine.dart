import 'dart:convert';

class Routine {
  final String id;
  final String name;
  final List<String> exerciseIds;
  final DateTime createdAt;

  const Routine({
    required this.id,
    required this.name,
    required this.exerciseIds,
    required this.createdAt,
  });

  factory Routine.fromMap(Map<String, Object?> map) => Routine(
        id: map['id'] as String,
        name: map['name'] as String,
        exerciseIds: (jsonDecode(map['exercise_ids'] as String) as List).cast<String>(),
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'exercise_ids': jsonEncode(exerciseIds),
        'created_at': createdAt.millisecondsSinceEpoch,
      };
}
