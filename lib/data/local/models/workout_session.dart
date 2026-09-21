class WorkoutSession {
  final String id;
  final String? routineId;
  final String name;
  final DateTime startedAt;
  final DateTime? finishedAt;

  const WorkoutSession({
    required this.id,
    required this.name,
    required this.startedAt,
    this.routineId,
    this.finishedAt,
  });

  bool get isActive => finishedAt == null;

  Duration? get duration =>
      finishedAt == null ? null : finishedAt!.difference(startedAt);

  factory WorkoutSession.fromMap(Map<String, Object?> map) => WorkoutSession(
        id: map['id'] as String,
        routineId: map['routine_id'] as String?,
        name: map['name'] as String,
        startedAt: DateTime.fromMillisecondsSinceEpoch(map['started_at'] as int),
        finishedAt: map['finished_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(map['finished_at'] as int),
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'routine_id': routineId,
        'name': name,
        'started_at': startedAt.millisecondsSinceEpoch,
        'finished_at': finishedAt?.millisecondsSinceEpoch,
      };
}
