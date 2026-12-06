import 'package:drift/drift.dart';

import '../../models/set_kind.dart';
import '../app_database.dart';
import '../tables/tables.dart';

part 'sessions_dao.g.dart';

@DriftAccessor(tables: [WorkoutSessions, SessionExercises, SessionSets])
class SessionsDao extends DatabaseAccessor<PoundDatabase> with _$SessionsDaoMixin {
  SessionsDao(super.attachedDatabase);

  // ---- sessions ----

  /// Inserts a session with its exercises and sets in one transaction.
  Future<void> insertWorkout(
    WorkoutSessionsCompanion session,
    List<SessionExercisesCompanion> exercises,
    List<SessionSetsCompanion> sets,
  ) => transaction(() async {
    await into(workoutSessions).insert(session);
    await batch((b) {
      b.insertAll(sessionExercises, exercises);
      b.insertAll(sessionSets, sets);
    });
  });

  Future<SessionRow?> byId(String id) => (select(workoutSessions)..where((s) => s.id.equals(id))).getSingleOrNull();

  /// The unfinished session, if any (to resume after the app was closed).
  Future<SessionRow?> active() =>
      (select(workoutSessions)
            ..where((s) => s.finishedAt.isNull())
            ..orderBy([(s) => OrderingTerm.desc(s.startedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<void> finish(
    String id, {
    required DateTime at,
    required int duration,
    required double volume,
    required int sets,
  }) => (update(workoutSessions)..where((s) => s.id.equals(id))).write(
    WorkoutSessionsCompanion(
      finishedAt: Value(at),
      durationSeconds: Value(duration),
      totalVolumeKg: Value(volume),
      setCount: Value(sets),
    ),
  );

  Future<int> removeSession(String id) => (delete(workoutSessions)..where((s) => s.id.equals(id))).go();

  /// Finished sessions started in [from, to), newest first. Week tracking and history.
  Stream<List<SessionRow>> watchFinishedBetween(DateTime from, DateTime to) =>
      (select(workoutSessions)
            ..where(
              (s) =>
                  s.finishedAt.isNotNull() &
                  s.startedAt.isBiggerOrEqualValue(from) &
                  s.startedAt.isSmallerThanValue(to),
            )
            ..orderBy([(s) => OrderingTerm.desc(s.startedAt)]))
          .watch();

  /// Emits whenever the active (unfinished) session appears or goes away.
  Stream<SessionRow?> watchActive() =>
      (select(workoutSessions)
            ..where((s) => s.finishedAt.isNull())
            ..orderBy([(s) => OrderingTerm.desc(s.startedAt)])
            ..limit(1))
          .watchSingleOrNull();

  // ---- exercises in a session ----

  Future<List<SessionExerciseRow>> exercisesOf(String sessionId) =>
      (select(sessionExercises)
            ..where((x) => x.sessionId.equals(sessionId))
            ..orderBy([(x) => OrderingTerm.asc(x.position)]))
          .get();

  Future<void> insertExercise(SessionExercisesCompanion e, List<SessionSetsCompanion> sets) => transaction(() async {
    await into(sessionExercises).insert(e);
    await batch((b) => b.insertAll(sessionSets, sets));
  });

  Future<void> updateExercise(String id, SessionExercisesCompanion change) =>
      (update(sessionExercises)..where((x) => x.id.equals(id))).write(change);

  Future<int> removeExercise(String id) => (delete(sessionExercises)..where((x) => x.id.equals(id))).go();

  /// Rewrites positions to match [orderedIds].
  Future<void> reorderExercises(List<String> orderedIds) => batch((b) {
    for (final (i, id) in orderedIds.indexed) {
      b.update(sessionExercises, SessionExercisesCompanion(position: Value(i)), where: (x) => x.id.equals(id));
    }
  });

  // ---- sets ----

  Future<List<SetRow>> setsOf(String sessionId) =>
      (select(sessionSets)
            ..where((x) => x.sessionId.equals(sessionId))
            ..orderBy([(x) => OrderingTerm.asc(x.setIndex)]))
          .get();

  Future<void> upsertSet(SessionSetsCompanion s) => into(sessionSets).insertOnConflictUpdate(s);

  Future<int> removeSet(String id) => (delete(sessionSets)..where((x) => x.id.equals(id))).go();

  /// Rewrites set indexes to match [orderedIds].
  Future<void> reindexSets(List<String> orderedIds) => batch((b) {
    for (final (i, id) in orderedIds.indexed) {
      b.update(sessionSets, SessionSetsCompanion(setIndex: Value(i)), where: (x) => x.id.equals(id));
    }
  });

  /// Deletes the sets of [sessionId] that weren't ticked.
  Future<int> removeUncompleted(String sessionId) =>
      (delete(sessionSets)..where((x) => x.sessionId.equals(sessionId) & x.completed.equals(false))).go();

  // ---- history ----

  /// Completed sets of each exercise from its most recent finished session ("previous"), excluding [excludeSession].
  Future<Map<String, List<SetRow>>> lastSetsFor(Iterable<String> exerciseIds, {String? excludeSession}) async {
    final ids = exerciseIds.toSet();
    if (ids.isEmpty) return const {};
    final q =
        select(sessionSets).join([innerJoin(workoutSessions, workoutSessions.id.equalsExp(sessionSets.sessionId))])
          ..where(
            sessionSets.exerciseId.isIn(ids) &
                sessionSets.completed.equals(true) &
                workoutSessions.finishedAt.isNotNull() &
                (excludeSession == null ? const Constant(true) : workoutSessions.id.equals(excludeSession).not()),
          )
          ..orderBy([OrderingTerm.desc(workoutSessions.startedAt), OrderingTerm.asc(sessionSets.setIndex)]);
    final latestSession = <String, String>{};
    final out = <String, List<SetRow>>{};
    for (final r in await q.get()) {
      final s = r.readTable(sessionSets);
      final latest = latestSession.putIfAbsent(s.exerciseId, () => s.sessionId);
      if (latest == s.sessionId) (out[s.exerciseId] ??= []).add(s);
    }
    return out;
  }

  /// All completed, non-warm-up sets of [exerciseIds] in finished sessions other than [excludeSession]
  /// (for personal records).
  Future<List<SetRow>> historyFor(Iterable<String> exerciseIds, {required String excludeSession}) async {
    final ids = exerciseIds.toSet();
    if (ids.isEmpty) return const [];
    final q =
        select(sessionSets).join([innerJoin(workoutSessions, workoutSessions.id.equalsExp(sessionSets.sessionId))])
          ..where(
            sessionSets.exerciseId.isIn(ids) &
                sessionSets.completed.equals(true) &
                sessionSets.kind.equals(SetKind.warmup.name).not() &
                workoutSessions.finishedAt.isNotNull() &
                workoutSessions.id.equals(excludeSession).not(),
          );
    return [for (final r in await q.get()) r.readTable(sessionSets)];
  }
}
