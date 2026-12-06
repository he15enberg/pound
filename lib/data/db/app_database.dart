import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/exercises_dao.dart';
import 'daos/plan_dao.dart';
import 'daos/routines_dao.dart';
import 'daos/sessions_dao.dart';
import 'daos/settings_dao.dart';
import '../models/set_kind.dart';
import 'tables/converters.dart';
import 'tables/tables.dart';

part 'app_database.g.dart';

/// Pound's on-device database (drift on SQLite).
///
/// Weights are always stored in kg. Exercises are seeded from the bundled JSON; everything else is user data.
@DriftDatabase(
  tables: [Exercises, Routines, RoutineExercises, WeekPlan, WorkoutSessions, SessionExercises, SessionSets, Settings],
  daos: [ExercisesDao, RoutinesDao, PlanDao, SessionsDao, SettingsDao],
)
class PoundDatabase extends _$PoundDatabase {
  PoundDatabase(super.executor);

  /// Opens the database file in app-private storage.
  factory PoundDatabase.open() => PoundDatabase(
    driftDatabase(
      name: fileName,
      native: DriftNativeOptions(databasePath: () async => (await file()).path),
    ),
  );

  static const fileName = 'pound';

  /// The database file.
  static Future<File> file() async => File(p.join((await getApplicationSupportDirectory()).path, '$fileName.sqlite'));

  /// v1: exercises, routines, weekly plan, sessions, sets, settings.
  /// v2: session_exercises (order, rest, targets), set kinds, session totals.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Workout logging didn't exist in v1, so session tables held no user data: rebuild them.
        // Routines, the plan and settings are untouched.
        await m.deleteTable('session_sets');
        await m.deleteTable('workout_sessions');
        await m.createTable(workoutSessions);
        await m.createTable(sessionExercises);
        await m.createTable(sessionSets);
        for (final i in [
          idxSessionsStarted,
          idxSessionExercisesSession,
          idxSetsSession,
          idxSetsExercise,
          idxSetsSessionExercise,
        ]) {
          await m.createIndex(i);
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );
}
