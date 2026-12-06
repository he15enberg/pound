import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pound/core/muscles.dart';
import 'package:pound/data/db/app_database.dart';
import 'package:pound/data/models/exercise.dart';
import 'package:pound/data/models/set_kind.dart';
import 'package:pound/data/models/workout.dart';
import 'package:pound/data/models/workout_math.dart';
import 'package:pound/data/repositories/exercise_repository.dart';
import 'package:pound/data/repositories/routine_repository.dart';
import 'package:pound/data/repositories/session_repository.dart';

const _bench = Exercise(
  id: 'bench',
  name: 'bench press',
  gifAsset: 'x.gif',
  bodyParts: ['chest'],
  equipments: ['barbell'],
  targetMuscles: [MuscleId.chest],
  secondaryMuscles: [MuscleId.triceps],
  instructions: [],
);
const _pushup = Exercise(
  id: 'pushup',
  name: 'push-up',
  gifAsset: 'y.gif',
  bodyParts: ['chest'],
  equipments: ['body weight'],
  targetMuscles: [MuscleId.chest],
  secondaryMuscles: [],
  instructions: [],
);

void main() {
  group('WorkoutMath', () {
    test('prefill: targets first, then last time by position, then last time\'s last set', () {
      final prev = <PrevSet>[
        (weightKg: 20, reps: 12, kind: SetKind.warmup),
        (weightKg: 60, reps: 8, kind: SetKind.normal),
        (weightKg: 62.5, reps: 6, kind: SetKind.normal),
      ];
      expect(WorkoutMath.prefill(count: 3, previous: prev).map((v) => (v.weightKg, v.reps)), [
        (60.0, 8),
        (62.5, 6),
        (62.5, 6),
      ]);
      expect(WorkoutMath.prefill(count: 2, targetReps: 10, targetWeightKg: 50, previous: prev).first, (
        weightKg: 50.0,
        reps: 10,
      ));
      expect(WorkoutMath.prefill(count: 1, targetReps: 10).first, (weightKg: 0.0, reps: 10));
    });

    test('volume counts completed, non-warm-up sets only', () {
      final sets = [
        WorkoutSet(id: 'a', weightKg: 20, reps: 10, completed: true, kind: SetKind.warmup),
        WorkoutSet(id: 'b', weightKg: 60, reps: 8, completed: true),
        WorkoutSet(id: 'c', weightKg: 60, reps: 8),
        WorkoutSet(id: 'd', weightKg: 40, reps: 10, completed: true, kind: SetKind.drop),
      ];
      expect(WorkoutMath.volume(sets), 60 * 8 + 40 * 10);
    });

    test('Epley 1RM', () {
      expect(WorkoutMath.oneRepMax(100, 1), 100);
      expect(WorkoutMath.oneRepMax(60, 10), closeTo(80, 1e-9));
      expect(WorkoutMath.oneRepMax(0, 10), 0);
    });

    test('records: beaten values only, none without history', () {
      Workout w(double kg, int reps) => Workout(
        id: 's',
        name: 'Push',
        startedAt: DateTime(2026),
        exercises: [
          WorkoutExercise(
            id: 'e',
            exercise: _bench,
            sets: [WorkoutSet(id: '1', weightKg: kg, reps: reps, completed: true)],
          ),
        ],
      );
      final history = {
        'bench': [(weightKg: 60.0, reps: 8)],
      };
      expect(WorkoutMath.records(w(60, 8), history), isEmpty);
      expect(WorkoutMath.records(w(70, 8), const {}), isEmpty);
      final r = WorkoutMath.records(w(62.5, 8), history).map((r) => r.type).toSet();
      expect(r, {PrType.weight, PrType.oneRepMax, PrType.volume});
      // more reps at the same weight beats 1RM and volume, not weight
      expect(WorkoutMath.records(w(60, 10), history).map((r) => r.type).toSet(), {PrType.oneRepMax, PrType.volume});
    });

    test('records: most reps for bodyweight work', () {
      final w = Workout(
        id: 's',
        name: 'x',
        startedAt: DateTime(2026),
        exercises: [
          WorkoutExercise(
            id: 'e',
            exercise: _pushup,
            sets: [WorkoutSet(id: '1', reps: 25, completed: true)],
          ),
        ],
      );
      expect(
        WorkoutMath.records(w, {
          'pushup': [(weightKg: 0.0, reps: 20)],
        }).map((r) => r.type),
        [PrType.reps],
      );
    });
  });

  group('SessionRepository', () {
    late PoundDatabase db;
    late SessionRepository sessions;
    late RoutineRepository routines;

    setUp(() async {
      db = PoundDatabase(NativeDatabase.memory());
      await db.exercisesDao.insertAll([_bench.toCompanion(), _pushup.toCompanion()]);
      final exercises = ExerciseRepository(db);
      sessions = SessionRepository(db, exercises);
      routines = RoutineRepository(db);
    });

    tearDown(() => db.close());

    Future<void> logAll(Workout w, {double? kg, int? reps}) async {
      for (final e in w.exercises) {
        for (final (i, s) in e.sets.indexed) {
          s
            ..weightKg = kg ?? s.weightKg
            ..reps = reps ?? s.reps
            ..completed = true
            ..completedAt = DateTime.now();
          await sessions.saveSet(w.id, e, s, i);
        }
      }
    }

    test('start from routine copies exercises, targets and pre-filled sets', () async {
      final rid = await routines.save(
        name: 'Push',
        items: const [
          RoutineItem(exerciseId: 'bench', targetSets: 4, targetReps: 8, targetWeightKg: 60, restSeconds: 120),
        ],
      );
      final id = await sessions.startFromRoutine(rid);
      expect((await sessions.active())!.id, id);
      final w = (await sessions.load(id))!;
      expect(w.name, 'Push');
      expect(w.exercises.single.restSeconds, 120);
      expect(w.exercises.single.sets.map((s) => (s.weightKg, s.reps)), List.filled(4, (60.0, 8)));
    });

    test('finish keeps ticked sets, totals them, and the next workout sees them as previous', () async {
      final rid = await routines.save(
        name: 'Push',
        items: const [RoutineItem(exerciseId: 'bench', targetSets: 3, targetReps: 8)],
      );
      final w1 = (await sessions.load(await sessions.startFromRoutine(rid)))!;
      final e = w1.exercises.single;
      for (final (i, s) in e.sets.take(2).indexed) {
        s
          ..weightKg = 60
          ..completed = true
          ..completedAt = DateTime.now();
        await sessions.saveSet(w1.id, e, s, i);
      }
      final summary = await sessions.finish(w1);
      expect(summary.sets, 2);
      expect(summary.volumeKg, 2 * 60 * 8);
      expect(summary.records, isEmpty); // nothing to beat yet
      expect(await sessions.active(), isNull);
      expect((await sessions.load(w1.id))!.exercises.single.sets, hasLength(2)); // unticked set dropped

      // second workout: no target weight, so weights come from last time
      final w2 = (await sessions.load(await sessions.startFromRoutine(rid)))!;
      expect(w2.exercises.single.previous.map((p) => p.weightKg), [60, 60]);
      expect(w2.exercises.single.sets.map((s) => s.weightKg), [60, 60, 60]);

      await logAll(w2, kg: 65);
      final s2 = await sessions.finish(w2);
      expect(s2.records.map((r) => r.type), containsAll([PrType.weight, PrType.oneRepMax, PrType.volume]));
      expect(s2.records.first.weightKg, 65);
    });

    test('add / remove exercise, reorder, discard', () async {
      final id = await sessions.startEmpty();
      var w = (await sessions.load(id))!;
      final a = await sessions.addExercise(id, _bench, position: 0);
      final b = await sessions.addExercise(id, _pushup, position: 1, setCount: 2);
      expect(b.sets, hasLength(2));
      await sessions.reorderExercises([b.id, a.id]);
      w = (await sessions.load(id))!;
      expect(w.exercises.map((e) => e.exercise.id), ['pushup', 'bench']);
      await sessions.removeExercise(b.id);
      expect((await sessions.load(id))!.exercises.single.exercise.id, 'bench');
      await sessions.discard(id);
      expect(await sessions.load(id), isNull);
      expect(await db.sessionsDao.setsOf(id), isEmpty); // cascade
    });

    test('workouts left open use the last ticked set as the end time', () async {
      final id = await sessions.startEmpty();
      await sessions.addExercise(id, _bench, position: 0, setCount: 1);
      final w = (await sessions.load(id))!;
      final s = w.exercises.single.sets.single
        ..weightKg = 50
        ..reps = 5
        ..completed = true
        ..completedAt = DateTime.now().subtract(const Duration(hours: 5));
      await sessions.saveSet(id, w.exercises.single, s, 0);
      final summary = await sessions.finish(w);
      expect(summary.duration, lessThan(const Duration(minutes: 5)));
    });
  });

  test('migration v1 -> v2 keeps routines, plan and settings', () async {
    final v1 = File('test/fixtures/schema_v1.sql').readAsStringSync();
    final db = PoundDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final stmt in v1.split(';\n')) {
            final sql = stmt.trim().replaceAll(RegExp(r';$'), '');
            if (sql.isNotEmpty) raw.execute(sql);
          }
          raw
            ..execute("INSERT INTO exercises VALUES ('bench','bench press','x.gif','[]','[]','[\"chest\"]','[]','[]')")
            ..execute("INSERT INTO routines VALUES ('r1','Push',NULL,0,0)")
            ..execute("INSERT INTO routine_exercises VALUES ('re1','r1','bench',0,3,10,NULL,90)")
            ..execute("INSERT INTO week_plan VALUES (1,'r1')")
            ..execute("INSERT INTO settings VALUES ('theme_mode','\"dark\"')")
            ..execute("INSERT INTO workout_sessions VALUES ('old','r1','Push',0,NULL,NULL)")
            ..userVersion = 1;
        },
      ),
    );
    expect((await db.routinesDao.byId('r1'))!.name, 'Push');
    expect((await db.planDao.day(1))!.routineId, 'r1');
    expect(await db.settingsDao.read('theme_mode'), '"dark"');
    expect(await db.sessionsDao.active(), isNull); // old session table rebuilt
    // new tables work
    await db.sessionsDao.insertWorkout(
      WorkoutSessionsCompanion.insert(id: 's', name: 'x', startedAt: DateTime(2026), routineId: const Value('r1')),
      [SessionExercisesCompanion.insert(id: 'se', sessionId: 's', exerciseId: 'bench', position: 0)],
      [SessionSetsCompanion.insert(id: 'x', sessionExerciseId: 'se', sessionId: 's', exerciseId: 'bench', setIndex: 0)],
    );
    expect((await db.sessionsDao.setsOf('s')).single.kind, SetKind.normal);
    await db.close();
  });
}
