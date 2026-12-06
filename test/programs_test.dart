import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pound/data/db/app_database.dart';
import 'package:pound/data/models/exercise.dart';
import 'package:pound/data/programs/programs.dart';
import 'package:pound/data/repositories/plan_repository.dart';
import 'package:pound/data/repositories/routine_repository.dart';

void main() {
  final library = {
    for (final j in (jsonDecode(File('assets/data/exercises.json').readAsStringSync()) as List)) (j as Map)['id']: j,
  };

  for (final program in Programs.all) {
    test('${program.name}: every exercise exists in the library', () {
      for (final r in program.routines) {
        for (final it in r.items) {
          expect(library.containsKey(it.exerciseId), isTrue, reason: '${r.name}: ${it.exerciseId}');
        }
      }
    });
  }

  test('beginner PPL covers Mon–Sat, 5 exercises a day, 3 sets each', () {
    final p = Programs.beginnerPpl;
    expect(p.routines.map((r) => r.weekday), [1, 2, 3, 4, 5, 6]);
    for (final r in p.routines) {
      expect(r.items, hasLength(5));
      expect(r.items.every((i) => i.targetSets == 3), isTrue);
    }
  });

  test('applying a program creates routines and plans the week (Sunday rest)', () async {
    final db = PoundDatabase(NativeDatabase.memory());
    await db.exercisesDao.insertAll([
      for (final j in library.values) Exercise.fromSeedJson(j as Map<String, dynamic>).toCompanion(),
    ]);
    final routines = RoutineRepository(db);
    final plan = PlanRepository(db);
    await plan.setDay(DateTime.sunday, await routines.save(name: 'Old', items: const []));

    // same steps as PlanController.applyProgramNow
    final planned = <int, String>{};
    for (final r in Programs.beginnerPpl.routines) {
      planned[r.weekday] = await routines.save(name: r.name, items: r.items);
    }
    for (var d = 1; d <= 7; d++) {
      await plan.setDay(d, planned[d]);
    }

    final week = await plan.watchWeek().first;
    expect(week.keys.toList()..sort(), [1, 2, 3, 4, 5, 6]);
    final summaries = await routines.watchSummaries().first;
    expect(summaries.map((s) => s.name), containsAll(['Old', 'Push A · Chest', 'Legs B · Glutes']));
    expect(summaries.firstWhere((s) => s.name == 'Push A · Chest').exerciseCount, 5);
    await db.close();
  });
}
