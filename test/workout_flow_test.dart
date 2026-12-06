import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pound/core/muscles.dart';
import 'package:pound/data/db/app_database.dart';
import 'package:pound/data/models/exercise.dart';
import 'package:pound/data/repositories/exercise_repository.dart';
import 'package:pound/data/repositories/plan_repository.dart';
import 'package:pound/data/repositories/routine_repository.dart';
import 'package:pound/data/repositories/session_repository.dart';
import 'package:pound/data/repositories/settings_repository.dart';
import 'package:pound/data/services/settings_service.dart';
import 'package:pound/features/workout/controllers/workout_controller.dart';
import 'package:pound/navigation_menu.dart';
import 'package:pound/utils/theme/theme.dart';

const _bench = Exercise(
  id: 'bench',
  name: 'bench press',
  gifAsset: 'assets/gifs/missing.gif',
  bodyParts: ['chest'],
  equipments: ['barbell'],
  targetMuscles: [MuscleId.chest],
  secondaryMuscles: [],
  instructions: [],
);

void main() {
  late PoundDatabase db;
  late String routineId;

  Future<void> setUpApp(WidgetTester tester) async {
    await tester.runAsync(() async {
      // real fonts: the test default (Ahem) is much wider and would report false overflows
      for (final (family, files) in [
        ('Geist', ['Regular', 'Medium', 'SemiBold', 'Bold'].map((w) => 'assets/fonts/Geist-$w.ttf')),
        ('GeistMono', ['Regular', 'Medium', 'SemiBold'].map((w) => 'assets/fonts/GeistMono-$w.ttf')),
      ]) {
        final l = FontLoader(family);
        for (final f in files) {
          l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
        }
        await l.load();
      }
      db = PoundDatabase(NativeDatabase.memory());
      await db.exercisesDao.insertAll([_bench.toCompanion()]);
      final exercises = ExerciseRepository(db);
      final routines = RoutineRepository(db);
      Get
        ..put(db)
        ..put(exercises)
        ..put(routines)
        ..put(PlanRepository(db))
        ..put(SessionRepository(db, exercises))
        ..put(await SettingsService(SettingsRepository(db)).load());
      routineId = await routines.save(
        name: 'Push',
        items: const [
          RoutineItem(exerciseId: 'bench', targetSets: 2, targetReps: 8, targetWeightKg: 60, restSeconds: 90),
        ],
      );
    });
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(GetMaterialApp(theme: AppTheme.darkTheme, home: const NavigationMenu()));
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tearDownApp(WidgetTester tester) async {
    Get.delete<WorkoutController>(force: true);
    await tester.pumpWidget(const SizedBox());
    db.close().ignore();
    await tester.pump(const Duration(milliseconds: 100));
    Get.reset();
  }

  testWidgets('start, tick a set (rest starts), minimise, finish with summary', (tester) async {
    await setUpApp(tester);
    final c = WorkoutController.instance;

    c.start(routineId: routineId).ignore();
    await settle(tester);
    expect(find.text('Finish'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(c.workout.value!.totalSets, 2);

    // tick the first set
    final w = c.workout.value!;
    c.toggleSet(w.exercises.single, w.exercises.single.sets.first);
    await settle(tester);
    expect(find.text('REST'), findsOneWidget);
    expect(c.restRemaining, greaterThan(80));
    expect(find.text('1/2 sets'), findsOneWidget);

    // minimise: the mini bar shows the workout
    Get.back();
    await settle(tester);
    expect(find.text('Push'), findsWidgets);

    // finish (no confirm) -> summary
    c.finish(confirm: false).ignore();
    await settle(tester);
    expect(find.text('WORKOUT COMPLETE'), findsOneWidget);
    expect(c.isActive, isFalse);
    List<SetRow>? rows;
    db.sessionsDao.setsOf(w.id).then((r) => rows = r).ignore();
    await settle(tester);
    expect(rows, hasLength(1)); // the unticked set wasn't saved
    await tearDownApp(tester);
  });

  testWidgets('an unfinished workout is restored on launch', (tester) async {
    await setUpApp(tester);
    final c = WorkoutController.instance;
    c.start(routineId: routineId).ignore();
    await settle(tester);
    final id = c.workout.value!.id;

    // simulate a restart: new controller, same database
    Get.back();
    await settle(tester);
    Get.delete<WorkoutController>(force: true);
    final restored = Get.put(WorkoutController(), permanent: true);
    await settle(tester);
    expect(restored.workout.value?.id, id);
    await tearDownApp(tester);
  });
}
