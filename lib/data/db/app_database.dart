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
import 'tables/converters.dart';
import 'tables/tables.dart';

part 'app_database.g.dart';

/// Pound's on-device database (drift on SQLite).
///
/// Weights are always stored in kg. Exercises are seeded from the bundled JSON; everything else is user data.
@DriftDatabase(
  tables: [Exercises, Routines, RoutineExercises, WeekPlan, WorkoutSessions, SessionSets, Settings],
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
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );
}
