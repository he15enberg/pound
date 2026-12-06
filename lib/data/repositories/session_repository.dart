import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';

/// Workouts as performed: sessions and their sets.
class SessionRepository {
  SessionRepository(this._db);

  final PoundDatabase _db;
  static const _uuid = Uuid();

  /// Starts a session and returns its id.
  Future<String> start({required String name, String? routineId}) async {
    final id = _uuid.v4();
    await _db.sessionsDao.insertSession(
      WorkoutSessionsCompanion.insert(id: id, name: name, routineId: Value(routineId), startedAt: DateTime.now()),
    );
    return id;
  }

  Future<SessionRow?> active() => _db.sessionsDao.active();

  Future<void> finish(String id) => _db.sessionsDao.finish(id, DateTime.now());

  Future<void> discard(String id) => _db.sessionsDao.removeSession(id);

  Stream<List<SessionRow>> watchBetween(DateTime from, DateTime to) => _db.sessionsDao.watchBetween(from, to);

  Future<List<SetRow>> setsOf(String sessionId) => _db.sessionsDao.setsOf(sessionId);

  /// Inserts or updates a set. Pass [id] to update; returns the set id.
  Future<String> saveSet({
    String? id,
    required String sessionId,
    required String exerciseId,
    required int setIndex,
    required double weightKg,
    required int reps,
    bool completed = false,
  }) async {
    final sid = id ?? _uuid.v4();
    await _db.sessionsDao.upsertSet(
      SessionSetsCompanion.insert(
        id: sid,
        sessionId: sessionId,
        exerciseId: exerciseId,
        setIndex: setIndex,
        weightKg: Value(weightKg),
        reps: Value(reps),
        completed: Value(completed),
        completedAt: Value(completed ? DateTime.now() : null),
      ),
    );
    return sid;
  }

  Future<void> deleteSet(String id) => _db.sessionsDao.removeSet(id);

  /// What was lifted last time for [exerciseId].
  Future<List<SetRow>> lastSetsFor(String exerciseId) => _db.sessionsDao.lastSetsFor(exerciseId);
}
