// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_dao.dart';

// ignore_for_file: type=lint
mixin _$PlanDaoMixin on DatabaseAccessor<PoundDatabase> {
  $RoutinesTable get routines => attachedDatabase.routines;
  $WeekPlanTable get weekPlan => attachedDatabase.weekPlan;
  PlanDaoManager get managers => PlanDaoManager(this);
}

class PlanDaoManager {
  final _$PlanDaoMixin _db;
  PlanDaoManager(this._db);
  $$RoutinesTableTableManager get routines => $$RoutinesTableTableManager(_db.attachedDatabase, _db.routines);
  $$WeekPlanTableTableManager get weekPlan => $$WeekPlanTableTableManager(_db.attachedDatabase, _db.weekPlan);
}
