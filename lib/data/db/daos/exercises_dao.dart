import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/tables.dart';

part 'exercises_dao.g.dart';

@DriftAccessor(tables: [Exercises])
class ExercisesDao extends DatabaseAccessor<PoundDatabase> with _$ExercisesDaoMixin {
  ExercisesDao(super.attachedDatabase);

  Future<int> count() async {
    final c = exercises.id.count();
    return (await (selectOnly(exercises)..addColumns([c])).getSingle()).read(c) ?? 0;
  }

  Future<void> insertAll(List<ExercisesCompanion> rows) =>
      batch((b) => b.insertAll(exercises, rows, mode: InsertMode.insertOrReplace));

  Future<List<ExerciseRow>> all() => (select(exercises)..orderBy([(e) => OrderingTerm.asc(e.name)])).get();

  Future<List<ExerciseRow>> search(String query, {int limit = 60}) =>
      (select(exercises)
            ..where((e) => e.name.like('%$query%'))
            ..orderBy([(e) => OrderingTerm.asc(e.name)])
            ..limit(limit))
          .get();

  Future<ExerciseRow?> byId(String id) => (select(exercises)..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<List<ExerciseRow>> byIds(Iterable<String> ids) => (select(exercises)..where((e) => e.id.isIn(ids))).get();
}
