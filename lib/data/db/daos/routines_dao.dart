import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/tables.dart';

part 'routines_dao.g.dart';

@DriftAccessor(tables: [Routines, RoutineExercises, Exercises])
class RoutinesDao extends DatabaseAccessor<PoundDatabase> with _$RoutinesDaoMixin {
  RoutinesDao(super.attachedDatabase);

  Stream<List<RoutineRow>> watchAll() => (select(routines)..orderBy([(r) => OrderingTerm.asc(r.name)])).watch();

  /// Routines with their exercise rows and exercises, re-emitted when any of the three tables change.
  Stream<List<(RoutineRow, List<(RoutineExerciseRow, ExerciseRow)>)>> watchAllWithItems() {
    final q = select(routines).join([
      leftOuterJoin(routineExercises, routineExercises.routineId.equalsExp(routines.id)),
      leftOuterJoin(exercises, exercises.id.equalsExp(routineExercises.exerciseId)),
    ])..orderBy([OrderingTerm.asc(routines.createdAt), OrderingTerm.asc(routineExercises.position)]);
    return q.watch().map((rows) {
      final byId = <String, (RoutineRow, List<(RoutineExerciseRow, ExerciseRow)>)>{};
      for (final r in rows) {
        final routine = r.readTable(routines);
        final entry = byId.putIfAbsent(routine.id, () => (routine, []));
        final item = r.readTableOrNull(routineExercises);
        final ex = r.readTableOrNull(exercises);
        if (item != null && ex != null) entry.$2.add((item, ex));
      }
      return byId.values.toList();
    });
  }

  Future<RoutineRow?> byId(String id) => (select(routines)..where((r) => r.id.equals(id))).getSingleOrNull();

  Future<List<RoutineExerciseRow>> exercisesOf(String routineId) =>
      (select(routineExercises)
            ..where((x) => x.routineId.equals(routineId))
            ..orderBy([(x) => OrderingTerm.asc(x.position)]))
          .get();

  /// Saves a routine and replaces its exercise list, atomically.
  Future<void> save(RoutinesCompanion routine, List<RoutineExercisesCompanion> items) => transaction(() async {
    await into(routines).insertOnConflictUpdate(routine);
    await (delete(routineExercises)..where((x) => x.routineId.equals(routine.id.value))).go();
    await batch((b) => b.insertAll(routineExercises, items));
  });

  Future<int> remove(String id) => (delete(routines)..where((r) => r.id.equals(id))).go();
}
