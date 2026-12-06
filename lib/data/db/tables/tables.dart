import 'package:drift/drift.dart';

import '../../models/set_kind.dart';
import 'converters.dart';

/// Exercise library, seeded from assets/data/exercises.json on first launch.
/// Muscle lists hold MuscleId.id strings (see core/muscles.dart).
@DataClassName('ExerciseRow')
class Exercises extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get gifAsset => text()();
  TextColumn get bodyParts => text().map(const StringListConverter())();
  TextColumn get equipments => text().map(const StringListConverter())();
  TextColumn get targetMuscles => text().map(const StringListConverter())();
  TextColumn get secondaryMuscles => text().map(const StringListConverter())();
  TextColumn get instructions => text().map(const StringListConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

/// A workout template, e.g. "Push day".
@DataClassName('RoutineRow')
class Routines extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// An exercise inside a routine, in order, with its targets.
@DataClassName('RoutineExerciseRow')
@TableIndex(name: 'idx_routine_exercises_routine', columns: {#routineId})
class RoutineExercises extends Table {
  TextColumn get id => text()();
  TextColumn get routineId => text().references(Routines, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  IntColumn get position => integer()();
  IntColumn get targetSets => integer().withDefault(const Constant(3))();
  IntColumn get targetReps => integer().withDefault(const Constant(10))();
  RealColumn get targetWeightKg => real().nullable()();
  IntColumn get restSeconds => integer().withDefault(const Constant(90))();

  @override
  Set<Column> get primaryKey => {id};
}

/// The weekly plan: one row per weekday (1 = Monday … 7 = Sunday). No routine = rest day.
@DataClassName('PlanDayRow')
class WeekPlan extends Table {
  IntColumn get weekday => integer()(); // 1..7, checked in PlanRepository
  TextColumn get routineId => text().nullable().references(Routines, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column> get primaryKey => {weekday};
}

/// A performed workout. [finishedAt] is null while it's in progress.
/// The totals are written when it's finished, so lists and progress don't re-add every set.
@DataClassName('SessionRow')
@TableIndex(name: 'idx_sessions_started', columns: {#startedAt})
class WorkoutSessions extends Table {
  TextColumn get id => text()();
  TextColumn get routineId => text().nullable().references(Routines, #id, onDelete: KeyAction.setNull)();
  TextColumn get name => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get durationSeconds => integer().nullable()(); // v2
  RealColumn get totalVolumeKg => real().nullable()(); // v2
  IntColumn get setCount => integer().nullable()(); // v2

  @override
  Set<Column> get primaryKey => {id};
}

/// An exercise in a workout, in order (v2). Targets are copied from the routine when the workout starts,
/// so editing the routine later doesn't change history.
@DataClassName('SessionExerciseRow')
@TableIndex(name: 'idx_session_exercises_session', columns: {#sessionId})
class SessionExercises extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  IntColumn get position => integer()();
  IntColumn get restSeconds => integer().withDefault(const Constant(90))();
  IntColumn get targetSets => integer().nullable()();
  IntColumn get targetReps => integer().nullable()();
  RealColumn get targetWeightKg => real().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One logged set. Weight is always stored in kg; the unit setting only changes display.
/// [sessionId] and [exerciseId] are copied from the parent for fast history queries.
@DataClassName('SetRow')
@TableIndex(name: 'idx_sets_session', columns: {#sessionId})
@TableIndex(name: 'idx_sets_exercise', columns: {#exerciseId})
@TableIndex(name: 'idx_sets_session_exercise', columns: {#sessionExerciseId})
class SessionSets extends Table {
  TextColumn get id => text()();
  TextColumn get sessionExerciseId => text().references(SessionExercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get sessionId => text().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  IntColumn get setIndex => integer()();
  TextColumn get kind => textEnum<SetKind>().withDefault(Constant(SetKind.normal.name))();
  RealColumn get weightKg => real().withDefault(const Constant(0))();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Key-value app settings; values are JSON. Use SettingsRepository for typed access.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
