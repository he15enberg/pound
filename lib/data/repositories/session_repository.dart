import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import '../models/exercise.dart';
import '../models/routine_summary.dart';
import '../models/set_kind.dart';
import '../models/workout.dart';
import '../models/workout_math.dart';
import 'exercise_repository.dart';

/// Workouts as performed: starting, logging, finishing, history.
class SessionRepository {
  SessionRepository(this._db, this._exercises);

  final PoundDatabase _db;
  final ExerciseRepository _exercises;
  static const _uuid = Uuid();

  /// After this long without a ticked set, finishing uses the last activity as the end time.
  static const staleAfter = Duration(hours: 2);

  // ---- start ----

  /// Starts a workout from a routine: its exercises, targets and pre-filled sets. Returns the session id.
  Future<String> startFromRoutine(String routineId) async {
    final routine = await _db.routinesDao.byId(routineId);
    final items = await _db.routinesDao.exercisesOf(routineId);
    final previous = await _previous(items.map((i) => i.exerciseId));
    final sessionId = _uuid.v4();
    final exercises = <SessionExercisesCompanion>[];
    final sets = <SessionSetsCompanion>[];
    for (final (pos, it) in items.indexed) {
      final seId = _uuid.v4();
      exercises.add(
        SessionExercisesCompanion.insert(
          id: seId,
          sessionId: sessionId,
          exerciseId: it.exerciseId,
          position: pos,
          restSeconds: Value(it.restSeconds),
          targetSets: Value(it.targetSets),
          targetReps: Value(it.targetReps),
          targetWeightKg: Value(it.targetWeightKg),
        ),
      );
      final values = WorkoutMath.prefill(
        count: it.targetSets,
        targetReps: it.targetReps,
        targetWeightKg: it.targetWeightKg,
        previous: previous[it.exerciseId] ?? const [],
      );
      for (final (i, v) in values.indexed) {
        sets.add(
          _newSet(
            sessionId: sessionId,
            seId: seId,
            exerciseId: it.exerciseId,
            index: i,
            weightKg: v.weightKg,
            reps: v.reps,
          ),
        );
      }
    }
    await _db.sessionsDao.insertWorkout(
      WorkoutSessionsCompanion.insert(
        id: sessionId,
        name: routine?.name ?? 'Workout',
        routineId: Value(routineId),
        startedAt: DateTime.now(),
      ),
      exercises,
      sets,
    );
    return sessionId;
  }

  /// Starts a workout with no exercises. Returns the session id.
  Future<String> startEmpty({String name = 'Workout'}) async {
    final id = _uuid.v4();
    await _db.sessionsDao.insertWorkout(
      WorkoutSessionsCompanion.insert(id: id, name: name, startedAt: DateTime.now()),
      const [],
      const [],
    );
    return id;
  }

  // ---- read ----

  Future<SessionRow?> active() => _db.sessionsDao.active();

  Stream<SessionRow?> watchActive() => _db.sessionsDao.watchActive();

  Stream<List<SessionRow>> watchFinishedBetween(DateTime from, DateTime to) =>
      _db.sessionsDao.watchFinishedBetween(from, to);

  /// The whole workout with exercises, sets and last time's sets. Null if it doesn't exist.
  Future<Workout?> load(String sessionId) async {
    final session = await _db.sessionsDao.byId(sessionId);
    if (session == null) return null;
    final rows = await _db.sessionsDao.exercisesOf(sessionId);
    final sets = groupBy(await _db.sessionsDao.setsOf(sessionId), (SetRow s) => s.sessionExerciseId);
    final exercises = {for (final e in await _exercises.byIds(rows.map((r) => r.exerciseId).toList())) e.id: e};
    final previous = await _previous(rows.map((r) => r.exerciseId), excludeSession: sessionId);
    return Workout(
      id: session.id,
      name: session.name,
      routineId: session.routineId,
      startedAt: session.startedAt,
      exercises: [
        for (final r in rows)
          if (exercises[r.exerciseId] != null)
            WorkoutExercise(
              id: r.id,
              exercise: exercises[r.exerciseId]!,
              restSeconds: r.restSeconds,
              notes: r.notes,
              targetReps: r.targetReps,
              previous: previous[r.exerciseId] ?? const [],
              sets: [
                for (final s in sets[r.id] ?? const <SetRow>[])
                  WorkoutSet(
                    id: s.id,
                    kind: s.kind,
                    weightKg: s.weightKg,
                    reps: s.reps,
                    completed: s.completed,
                    completedAt: s.completedAt,
                  ),
              ],
            ),
      ],
    );
  }

  Future<Map<String, List<PrevSet>>> _previous(Iterable<String> exerciseIds, {String? excludeSession}) async {
    final rows = await _db.sessionsDao.lastSetsFor(exerciseIds, excludeSession: excludeSession);
    return rows.map((k, v) => MapEntry(k, [for (final s in v) (weightKg: s.weightKg, reps: s.reps, kind: s.kind)]));
  }

  // ---- edit ----

  /// Adds [exercise] at [position] with [setCount] pre-filled sets.
  Future<WorkoutExercise> addExercise(
    String sessionId,
    Exercise exercise, {
    required int position,
    int setCount = RoutineMath.defaultSets,
    int restSeconds = RoutineMath.defaultRest,
  }) async {
    final previous = (await _previous([exercise.id], excludeSession: sessionId))[exercise.id] ?? const [];
    final seId = _uuid.v4();
    final values = WorkoutMath.prefill(count: setCount, previous: previous);
    final sets = [
      for (final (i, v) in values.indexed)
        _newSet(
          sessionId: sessionId,
          seId: seId,
          exerciseId: exercise.id,
          index: i,
          weightKg: v.weightKg,
          reps: v.reps,
        ),
    ];
    await _db.sessionsDao.insertExercise(
      SessionExercisesCompanion.insert(
        id: seId,
        sessionId: sessionId,
        exerciseId: exercise.id,
        position: position,
        restSeconds: Value(restSeconds),
      ),
      sets,
    );
    return WorkoutExercise(
      id: seId,
      exercise: exercise,
      restSeconds: restSeconds,
      previous: previous,
      sets: [for (final s in sets) WorkoutSet(id: s.id.value, weightKg: s.weightKg.value, reps: s.reps.value)],
    );
  }

  Future<void> removeExercise(String seId) => _db.sessionsDao.removeExercise(seId);

  Future<void> reorderExercises(List<String> seIds) => _db.sessionsDao.reorderExercises(seIds);

  Future<void> setRest(String seId, int seconds) =>
      _db.sessionsDao.updateExercise(seId, SessionExercisesCompanion(restSeconds: Value(seconds)));

  Future<void> setNote(String seId, String? note) => _db.sessionsDao.updateExercise(
    seId,
    SessionExercisesCompanion(notes: Value(note == null || note.trim().isEmpty ? null : note.trim())),
  );

  /// Inserts or updates [set] at [index] of the exercise.
  Future<void> saveSet(String sessionId, WorkoutExercise e, WorkoutSet set, int index) => _db.sessionsDao.upsertSet(
    SessionSetsCompanion.insert(
      id: set.id,
      sessionExerciseId: e.id,
      sessionId: sessionId,
      exerciseId: e.exercise.id,
      setIndex: index,
      kind: Value(set.kind),
      weightKg: Value(set.weightKg),
      reps: Value(set.reps),
      completed: Value(set.completed),
      completedAt: Value(set.completedAt),
    ),
  );

  Future<void> deleteSet(String id) => _db.sessionsDao.removeSet(id);

  Future<void> reindexSets(List<String> ids) => _db.sessionsDao.reindexSets(ids);

  /// A new set id (sets are created in memory first, then saved).
  String newId() => _uuid.v4();

  /// Last time's sets for [exerciseId] (excluding [sessionId]).
  Future<List<PrevSet>> previousFor(String exerciseId, {required String sessionId}) async =>
      (await _previous([exerciseId], excludeSession: sessionId))[exerciseId] ?? const [];

  // ---- finish ----

  /// Records, totals and the end time; drops unticked sets and empty exercises. Returns the summary.
  Future<WorkoutSummary> finish(Workout w) async {
    final now = DateTime.now();
    final last = w.lastActivity;
    final end = last != null && now.difference(last) > staleAfter ? last.add(const Duration(minutes: 1)) : now;
    final duration = end.difference(w.startedAt);

    final historyRows = await _db.sessionsDao.historyFor(w.exercises.map((e) => e.exercise.id), excludeSession: w.id);
    final history = groupBy(
      historyRows,
      (SetRow s) => s.exerciseId,
    ).map((k, v) => MapEntry(k, [for (final s in v) (weightKg: s.weightKg, reps: s.reps)]));
    final records = WorkoutMath.records(w, history);
    final volume = WorkoutMath.volume(w.allSets);
    final setCount = w.allSets.where((s) => s.completed && s.kind.countsTowardsStats).length;
    final doneExercises = w.exercises.where((e) => e.doneCount > 0).toList();

    await _db.transaction(() async {
      await _db.sessionsDao.removeUncompleted(w.id);
      for (final e in w.exercises.where((e) => e.doneCount == 0)) {
        await _db.sessionsDao.removeExercise(e.id);
      }
      await _db.sessionsDao.finish(w.id, at: end, duration: duration.inSeconds, volume: volume, sets: setCount);
    });

    return WorkoutSummary(
      name: w.name,
      duration: duration,
      volumeKg: volume,
      sets: setCount,
      exercises: doneExercises.length,
      records: records,
    );
  }

  Future<void> discard(String id) => _db.sessionsDao.removeSession(id);

  SessionSetsCompanion _newSet({
    required String sessionId,
    required String seId,
    required String exerciseId,
    required int index,
    required double weightKg,
    required int reps,
  }) => SessionSetsCompanion.insert(
    id: _uuid.v4(),
    sessionExerciseId: seId,
    sessionId: sessionId,
    exerciseId: exerciseId,
    setIndex: index,
    kind: const Value(SetKind.normal),
    weightKg: Value(weightKg),
    reps: Value(reps),
  );
}
