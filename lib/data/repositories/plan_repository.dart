import '../db/app_database.dart';

/// The weekly plan: which routine is on which weekday (1 = Monday … 7 = Sunday).
class PlanRepository {
  PlanRepository(this._db);

  final PoundDatabase _db;

  /// weekday -> routine id. Missing weekdays are rest days.
  Stream<Map<int, String>> watchWeek() => _db.planDao.watchWeek().map(
    (rows) => {
      for (final r in rows)
        if (r.routineId != null) r.weekday: r.routineId!,
    },
  );

  Future<String?> routineFor(int weekday) async => (await _db.planDao.day(weekday))?.routineId;

  /// Null [routineId] makes [weekday] a rest day.
  Future<void> setDay(int weekday, String? routineId) {
    assert(weekday >= DateTime.monday && weekday <= DateTime.sunday);
    return _db.planDao.setDay(weekday, routineId);
  }
}
