import 'set_kind.dart';
import 'exercise.dart';

/// One set in the active workout (mutable; the controller writes every change through).
class WorkoutSet {
  WorkoutSet({
    required this.id,
    this.kind = SetKind.normal,
    this.weightKg = 0,
    this.reps = 0,
    this.completed = false,
    this.completedAt,
  });

  final String id;
  SetKind kind;
  double weightKg;
  int reps;
  bool completed;
  DateTime? completedAt;

  double get volume => weightKg * reps;
}

/// A previous set, for the PREV column.
typedef PrevSet = ({double weightKg, int reps, SetKind kind});

/// An exercise in the active workout.
class WorkoutExercise {
  WorkoutExercise({
    required this.id,
    required this.exercise,
    required this.sets,
    this.restSeconds = 90,
    this.notes,
    this.targetReps,
    this.previous = const [],
  });

  /// session_exercises id.
  final String id;
  Exercise exercise;
  final List<WorkoutSet> sets;
  int restSeconds;
  String? notes;
  int? targetReps;

  /// Last time's completed sets, in order.
  List<PrevSet> previous;

  int get doneCount => sets.where((s) => s.completed).length;
}

/// The workout being logged.
class Workout {
  Workout({required this.id, required this.name, required this.startedAt, required this.exercises, this.routineId});

  final String id;
  final String name;
  final String? routineId;
  final DateTime startedAt;
  final List<WorkoutExercise> exercises;

  Iterable<WorkoutSet> get allSets => exercises.expand((e) => e.sets);

  int get completedSets => allSets.where((s) => s.completed).length;

  int get totalSets => allSets.length;

  /// Last time a set was ticked (for finishing a workout that was left open).
  DateTime? get lastActivity {
    DateTime? last;
    for (final s in allSets) {
      final t = s.completedAt;
      if (t != null && (last == null || t.isAfter(last))) last = t;
    }
    return last;
  }
}

/// A record set in a workout.
enum PrType {
  weight('Heaviest weight'),
  oneRepMax('Best est. 1RM'),
  volume('Best set volume'),
  reps('Most reps');

  const PrType(this.label);
  final String label;
}

class PersonalRecord {
  const PersonalRecord({
    required this.exercise,
    required this.type,
    required this.weightKg,
    required this.reps,
    required this.value,
  });

  final Exercise exercise;
  final PrType type;

  /// The set that set it.
  final double weightKg;
  final int reps;

  /// kg for weight / 1RM / volume; reps for [PrType.reps].
  final double value;
}

/// What the finish sheet shows.
class WorkoutSummary {
  const WorkoutSummary({
    required this.name,
    required this.duration,
    required this.volumeKg,
    required this.sets,
    required this.exercises,
    required this.records,
  });

  final String name;
  final Duration duration;
  final double volumeKg;
  final int sets;
  final int exercises;
  final List<PersonalRecord> records;
}
