import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';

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
