/// Computed, not stored — derived from `session_sets` via
/// SessionRepository.personalRecords() (MAX weight per exercise, completed
/// sets only). Keeping this query-time avoids a denormalized table that
/// could drift out of sync with the actual logged sets.
class PersonalRecord {
  final String exerciseId;
  final double bestWeightKg;
  final int repsAtBest;
  final DateTime achievedAt;

  const PersonalRecord({
    required this.exerciseId,
    required this.bestWeightKg,
    required this.repsAtBest,
    required this.achievedAt,
  });

  factory PersonalRecord.fromRow(Map<String, Object?> row) => PersonalRecord(
        exerciseId: row['exercise_id'] as String,
        bestWeightKg: (row['weight_kg'] as num).toDouble(),
        repsAtBest: row['reps'] as int,
        achievedAt: DateTime.fromMillisecondsSinceEpoch(row['started_at'] as int),
      );
}
