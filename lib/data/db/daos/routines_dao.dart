import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/tables.dart';

part 'routines_dao.g.dart';

@DriftAccessor(tables: [Routines, RoutineExercises])
class RoutinesDao extends DatabaseAccessor<PoundDatabase> with _$RoutinesDaoMixin {
  RoutinesDao(super.attachedDatabase);

  Stream<List<RoutineRow>> watchAll() => (select(routines)..orderBy([(r) => OrderingTerm.asc(r.name)])).watch();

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
