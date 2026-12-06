import 'package:collection/collection.dart';

import 'set_kind.dart';
import 'workout.dart';

/// Pure workout maths: pre-filling sets, volume, estimated 1RM and personal records.
abstract final class WorkoutMath {
  /// Values for [count] new sets: the routine's targets, falling back to last time's set at the same position
  /// (or last time's last set).
  static List<({double weightKg, int reps})> prefill({
    required int count,
    int? targetReps,
    double? targetWeightKg,
    List<PrevSet> previous = const [],
  }) {
    final working = previous.where((p) => p.kind != SetKind.warmup).toList();
    return [
      for (var i = 0; i < count; i++)
        () {
          final prev = i < working.length ? working[i] : working.lastOrNull;
          return (weightKg: targetWeightKg ?? prev?.weightKg ?? 0.0, reps: targetReps ?? prev?.reps ?? 0);
        }(),
    ];
  }

  /// Values for a set added with "+ Add set": a copy of the set above, or [prefill] for the first.
  static ({double weightKg, int reps}) nextSet(WorkoutExercise e) {
    final last = e.sets.lastOrNull;
    if (last != null) return (weightKg: last.weightKg, reps: last.reps);
    return prefill(count: 1, targetReps: e.targetReps, previous: e.previous).first;
  }

  /// Sum of weight × reps over completed sets that count (not warm-ups).
  static double volume(Iterable<WorkoutSet> sets) =>
      sets.where((s) => s.completed && s.kind.countsTowardsStats).fold(0.0, (v, s) => v + s.volume);

  /// Epley estimate. 0 for no reps or no weight.
  static double oneRepMax(double weightKg, int reps) {
    if (reps <= 0 || weightKg <= 0) return 0;
    if (reps == 1) return weightKg;
    return weightKg * (1 + reps / 30);
  }

  /// Records beaten in [workout] compared with [history] (completed, non-warm-up sets of earlier workouts,
  /// by exercise id). An exercise with no history sets no records: there's nothing to beat yet.
  /// At most one record per type per exercise (the best set).
  static List<PersonalRecord> records(Workout workout, Map<String, List<({double weightKg, int reps})>> history) {
    const eps = 1e-6;
    final out = <PersonalRecord>[];
    for (final e in workout.exercises) {
      final past = history[e.exercise.id];
      if (past == null || past.isEmpty) continue;
      final sets = e.sets.where((s) => s.completed && s.kind.countsTowardsStats && s.reps > 0).toList();
      if (sets.isEmpty) continue;

      double best(double Function(double w, int r) f) => past.map((p) => f(p.weightKg, p.reps)).max;
      void check(PrType type, double Function(double w, int r) f) {
        final top = sets.reduce((a, b) => f(b.weightKg, b.reps) > f(a.weightKg, a.reps) ? b : a);
        final value = f(top.weightKg, top.reps);
        if (value > best(f) + eps && value > 0) {
          out.add(
            PersonalRecord(exercise: e.exercise, type: type, weightKg: top.weightKg, reps: top.reps, value: value),
          );
        }
      }

      check(PrType.weight, (w, r) => w);
      check(PrType.oneRepMax, oneRepMax);
      check(PrType.volume, (w, r) => w * r);
      // most reps only for bodyweight work, where weight records don't apply
      if (sets.every((s) => s.weightKg == 0) && past.every((p) => p.weightKg == 0)) {
        check(PrType.reps, (w, r) => r.toDouble());
      }
    }
    return out;
  }
}
