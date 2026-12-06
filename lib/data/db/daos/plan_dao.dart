import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/tables.dart';

part 'plan_dao.g.dart';

@DriftAccessor(tables: [WeekPlan])
class PlanDao extends DatabaseAccessor<PoundDatabase> with _$PlanDaoMixin {
  PlanDao(super.attachedDatabase);

  /// Planned days only; a weekday with no row is a rest day.
  Stream<List<PlanDayRow>> watchWeek() => (select(weekPlan)..orderBy([(d) => OrderingTerm.asc(d.weekday)])).watch();

  Future<PlanDayRow?> day(int weekday) => (select(weekPlan)..where((d) => d.weekday.equals(weekday))).getSingleOrNull();

  /// Assigns [routineId] to [weekday]; null makes it a rest day.
  Future<void> setDay(int weekday, String? routineId) => routineId == null
      ? (delete(weekPlan)..where((d) => d.weekday.equals(weekday))).go()
      : into(
          weekPlan,
        ).insertOnConflictUpdate(WeekPlanCompanion.insert(weekday: Value(weekday), routineId: Value(routineId)));
}
