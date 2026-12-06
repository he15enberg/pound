import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pound/data/db/app_database.dart';
import 'package:pound/data/repositories/plan_repository.dart';
import 'package:pound/data/repositories/routine_repository.dart';
import 'package:pound/data/repositories/session_repository.dart';
import 'package:pound/data/repositories/settings_repository.dart';

void main() {
  late PoundDatabase db;

  setUp(() async {
    db = PoundDatabase(NativeDatabase.memory());
    await db.exercisesDao.insertAll([
      ExercisesCompanion.insert(
        id: 'bench',
        name: 'bench press',
        gifAsset: 'assets/gifs/x.gif',
        bodyParts: const ['chest'],
        equipments: const ['barbell'],
        targetMuscles: const ['chest'],
        secondaryMuscles: const ['triceps'],
        instructions: const ['push'],
      ),
    ]);
  });

  tearDown(() => db.close());

  test('exercise list round trip', () async {
    expect(await db.exercisesDao.count(), 1);
    final e = await db.exercisesDao.byId('bench');
    expect(e!.secondaryMuscles, ['triceps']);
    expect((await db.exercisesDao.search('bench')).length, 1);
  });

  test('routine, weekly plan and rest day', () async {
    final routines = RoutineRepository(db);
    final plan = PlanRepository(db);
    final id = await routines.save(
      name: 'Push',
      items: const [RoutineItem(exerciseId: 'bench', targetSets: 4, targetReps: 8, targetWeightKg: 60)],
    );
    expect((await routines.exercisesOf(id)).single.targetSets, 4);

    await plan.setDay(DateTime.monday, id);
    expect(await plan.routineFor(DateTime.monday), id);
    expect(await plan.watchWeek().first, {DateTime.monday: id});

    await plan.setDay(DateTime.monday, null);
    expect(await plan.routineFor(DateTime.monday), isNull);

    // deleting a routine clears it from the plan
    await plan.setDay(DateTime.friday, id);
    await routines.delete(id);
    expect(await plan.routineFor(DateTime.friday), isNull);
  });

  test('routine summaries: counts, muscles, estimate, live updates', () async {
    final routines = RoutineRepository(db);
    final stream = routines.watchSummaries();
    expect(await stream.first, isEmpty);
    final id = await routines.save(
      name: 'Push',
      items: const [
        RoutineItem(exerciseId: 'bench', targetSets: 4, restSeconds: 90),
        RoutineItem(exerciseId: 'bench', targetSets: 3, restSeconds: 60),
      ],
    );
    final s = (await stream.first).single;
    expect(s.id, id);
    expect(s.exerciseCount, 2);
    expect(s.setCount, 7);
    expect(s.muscles.first.id, 'chest');
    expect(s.exerciseNames, ['bench press', 'bench press']);
    // 7 sets * 40 s + rests (3*90 + 2*60) + 2 * 60 s changeover = 790 s ≈ 13 min -> 15
    expect(s.estimatedMinutes, 15);

    // editing replaces the exercise list
    await routines.save(
      id: id,
      name: 'Push A',
      items: const [RoutineItem(exerciseId: 'bench')],
    );
    final edited = (await stream.first).single;
    expect(edited.name, 'Push A');
    expect(edited.exerciseCount, 1);
  });

  test('sessions, sets and last time', () async {
    final sessions = SessionRepository(db);
    final s1 = await sessions.start(name: 'Push');
    expect((await sessions.active())!.id, s1);
    await sessions.saveSet(sessionId: s1, exerciseId: 'bench', setIndex: 0, weightKg: 60, reps: 8, completed: true);
    await sessions.saveSet(sessionId: s1, exerciseId: 'bench', setIndex: 1, weightKg: 60, reps: 7, completed: true);
    await sessions.finish(s1);
    expect(await sessions.active(), isNull);

    final last = await sessions.lastSetsFor('bench');
    expect(last.map((s) => s.reps), [8, 7]);

    await sessions.discard(s1);
    expect(await sessions.setsOf(s1), isEmpty); // cascade
  });

  test('settings store typed values', () async {
    final repo = SettingsRepository(db);
    await repo.setString(SettingKeys.themeMode, 'dark');
    await repo.setInt(SettingKeys.restSeconds, 120);
    await repo.setBool(SettingKeys.onboardingCompleted, value: true);
    expect(await repo.getString(SettingKeys.themeMode), 'dark');
    expect(await repo.getInt(SettingKeys.restSeconds), 120);
    expect(await repo.getBool(SettingKeys.onboardingCompleted), isTrue);
  });
}
