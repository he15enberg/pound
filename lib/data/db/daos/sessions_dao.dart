import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/tables.dart';

part 'sessions_dao.g.dart';

@DriftAccessor(tables: [WorkoutSessions, SessionSets])
class SessionsDao extends DatabaseAccessor<PoundDatabase> with _$SessionsDaoMixin {
  SessionsDao(super.attachedDatabase);

  Future<void> insertSession(WorkoutSessionsCompanion s) => into(workoutSessions).insert(s);

  /// The unfinished session, if any (to resume after the app was closed).
  Future<SessionRow?> active() =>
      (select(workoutSessions)
            ..where((s) => s.finishedAt.isNull())
            ..orderBy([(s) => OrderingTerm.desc(s.startedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<void> finish(String id, DateTime at) =>
      (update(workoutSessions)..where((s) => s.id.equals(id))).write(WorkoutSessionsCompanion(finishedAt: Value(at)));

  Future<int> removeSession(String id) => (delete(workoutSessions)..where((s) => s.id.equals(id))).go();

  /// Sessions started in [from, to), newest first. Used for week tracking and history.
  Stream<List<SessionRow>> watchBetween(DateTime from, DateTime to) =>
      (select(workoutSessions)
            ..where((s) => s.startedAt.isBiggerOrEqualValue(from) & s.startedAt.isSmallerThanValue(to))
            ..orderBy([(s) => OrderingTerm.desc(s.startedAt)]))
          .watch();

  Future<List<SetRow>> setsOf(String sessionId) =>
      (select(sessionSets)
            ..where((x) => x.sessionId.equals(sessionId))
            ..orderBy([(x) => OrderingTerm.asc(x.setIndex)]))
          .get();

  Future<void> upsertSet(SessionSetsCompanion s) => into(sessionSets).insertOnConflictUpdate(s);

  Future<int> removeSet(String id) => (delete(sessionSets)..where((x) => x.id.equals(id))).go();

  /// Completed sets of [exerciseId] from the most recent finished session that has any ("last time").
  Future<List<SetRow>> lastSetsFor(String exerciseId) async {
    final q =
        select(sessionSets).join([innerJoin(workoutSessions, workoutSessions.id.equalsExp(sessionSets.sessionId))])
          ..where(
            sessionSets.exerciseId.equals(exerciseId) &
                sessionSets.completed.equals(true) &
                workoutSessions.finishedAt.isNotNull(),
          )
          ..orderBy([OrderingTerm.desc(workoutSessions.startedAt), OrderingTerm.asc(sessionSets.setIndex)]);
    final rows = await q.get();
    if (rows.isEmpty) return const [];
    final latest = rows.first.readTable(sessionSets).sessionId;
    return [
      for (final r in rows)
        if (r.readTable(sessionSets).sessionId == latest) r.readTable(sessionSets),
    ];
  }
}
