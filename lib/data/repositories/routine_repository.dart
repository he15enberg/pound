import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../../core/muscles.dart';
import '../db/app_database.dart';
import '../models/routine_summary.dart';

/// One exercise slot when saving a routine.
class RoutineItem {
  const RoutineItem({
    required this.exerciseId,
    this.targetSets = 3,
    this.targetReps = 10,
    this.targetWeightKg,
    this.restSeconds = 90,
  });

  final String exerciseId;
  final int targetSets;
  final int targetReps;
  final double? targetWeightKg;
  final int restSeconds;
}

class RoutineRepository {
  RoutineRepository(this._db);

  final PoundDatabase _db;
  static const _uuid = Uuid();

  Stream<List<RoutineRow>> watchAll() => _db.routinesDao.watchAll();

  /// Routines for lists, oldest first, with counts, muscles and a time estimate.
  Stream<List<RoutineSummary>> watchSummaries() => _db.routinesDao.watchAllWithItems().map(
    (list) => [
      for (final (r, items) in list)
        RoutineSummary(
          id: r.id,
          name: r.name,
          exerciseCount: items.length,
          setCount: items.fold(0, (n, it) => n + it.$1.targetSets),
          muscles: _rankMuscles(items.map((it) => it.$2)),
          estimatedMinutes: RoutineMath.estimateMinutes(
            items.map((it) => (sets: it.$1.targetSets, restSeconds: it.$1.restSeconds)),
          ),
          exerciseNames: [for (final it in items) it.$2.name],
        ),
    ],
  );

  static List<MuscleId> _rankMuscles(Iterable<ExerciseRow> exercises) {
    final counts = <MuscleId, int>{};
    for (final e in exercises) {
      for (final id in e.targetMuscles) {
        final m = MuscleId.fromId(id);
        if (m != null) counts[m] = (counts[m] ?? 0) + 1;
      }
    }
    return (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).map((e) => e.key).toList();
  }

  Future<RoutineRow?> byId(String id) => _db.routinesDao.byId(id);

  Future<List<RoutineExerciseRow>> exercisesOf(String routineId) => _db.routinesDao.exercisesOf(routineId);

  /// Creates (no [id]) or updates a routine with its exercises in order. Returns the routine id.
  Future<String> save({String? id, required String name, String? notes, required List<RoutineItem> items}) async {
    final now = DateTime.now();
    final existing = id == null ? null : await _db.routinesDao.byId(id);
    final rid = id ?? _uuid.v4();
    await _db.routinesDao.save(
      RoutinesCompanion(
        id: Value(rid),
        name: Value(name),
        notes: Value(notes),
        createdAt: Value(existing?.createdAt ?? now),
        updatedAt: Value(now),
      ),
      [
        for (final (i, it) in items.indexed)
          RoutineExercisesCompanion.insert(
            id: _uuid.v4(),
            routineId: rid,
            exerciseId: it.exerciseId,
            position: i,
            targetSets: Value(it.targetSets),
            targetReps: Value(it.targetReps),
            targetWeightKg: Value(it.targetWeightKg),
            restSeconds: Value(it.restSeconds),
          ),
      ],
    );
    return rid;
  }

  Future<void> delete(String id) => _db.routinesDao.remove(id);
}
