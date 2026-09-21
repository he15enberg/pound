class SetEntry {
  final String id;
  final String sessionId;
  final String exerciseId;
  final int setIndex;
  final double weightKg;
  final int reps;
  final bool completed;

  const SetEntry({
    required this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.setIndex,
    required this.weightKg,
    required this.reps,
    required this.completed,
  });

  SetEntry copyWith({double? weightKg, int? reps, bool? completed}) => SetEntry(
        id: id,
        sessionId: sessionId,
        exerciseId: exerciseId,
        setIndex: setIndex,
        weightKg: weightKg ?? this.weightKg,
        reps: reps ?? this.reps,
        completed: completed ?? this.completed,
      );

  factory SetEntry.fromMap(Map<String, Object?> map) => SetEntry(
        id: map['id'] as String,
        sessionId: map['session_id'] as String,
        exerciseId: map['exercise_id'] as String,
        setIndex: map['set_index'] as int,
        weightKg: (map['weight_kg'] as num).toDouble(),
        reps: map['reps'] as int,
        completed: (map['completed'] as int) == 1,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'session_id': sessionId,
        'exercise_id': exerciseId,
        'set_index': setIndex,
        'weight_kg': weightKg,
        'reps': reps,
        'completed': completed ? 1 : 0,
      };
}
