import 'dart:async';

import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/dialogs/p_dialogs.dart';
import '../../../common/widgets/p_week_strip.dart';
import '../../../common/widgets/loaders.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/routine_summary.dart';
import '../../../data/programs/programs.dart';
import '../../../data/repositories/plan_repository.dart';
import '../../../data/repositories/routine_repository.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../utils/formatters/formatters.dart';
import '../../../utils/helpers/helper_functions.dart';
import '../../routines/screens/routine_editor_screen.dart';
import '../widgets/assign_day_sheet.dart';

/// One weekday in the plan.
class PlanDay {
  const PlanDay({required this.weekday, required this.date, required this.routine, this.done = false});

  /// 1 (Mon) … 7 (Sun).
  final int weekday;
  final DateTime date;

  /// Null = rest day.
  final RoutineSummary? routine;

  /// A workout was finished on this day.
  final bool done;

  /// Planned, in the past, and nothing done.
  bool get missed => routine != null && !done && isPast && !isToday;

  PDayState get state => done
      ? PDayState.done
      : missed
      ? PDayState.missed
      : routine != null
      ? PDayState.planned
      : PDayState.rest;

  bool get isToday => HelperFunctions.isSameDay(date, DateTime.now());
  bool get isPast => date.isBefore(HelperFunctions.startOfDay(DateTime.now()));
}

/// The weekly plan and the routines library. Lives for the whole app (bottom tab).
class PlanController extends GetxController {
  static PlanController get instance => Get.find();

  final _plan = Get.find<PlanRepository>();
  final _routines = Get.find<RoutineRepository>();
  final _sessions = Get.find<SessionRepository>();

  final week = <int, String>{}.obs;
  final routines = <RoutineSummary>[].obs;
  final loading = true.obs;

  /// Finished workouts this week (newest first).
  final weekSessions = <SessionRow>[].obs;

  final _subs = <StreamSubscription<dynamic>>[];

  @override
  void onInit() {
    super.onInit();
    _subs
      ..add(_plan.watchWeek().listen(week.assignAll))
      ..add(_watchThisWeek())
      ..add(
        _routines.watchSummaries().listen((list) {
          routines.assignAll(list);
          loading.value = false;
        }),
      );
  }

  @override
  void onClose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.onClose();
  }

  /// Finished workouts of the current week. Re-subscribes when the app outlives a Monday.
  StreamSubscription<dynamic> _watchThisWeek() {
    final monday = HelperFunctions.startOfWeek(DateTime.now());
    return _sessions.watchFinishedBetween(monday, monday.add(const Duration(days: 7))).listen(weekSessions.assignAll);
  }

  /// Weekdays with a finished workout this week.
  Set<int> get doneWeekdays => {for (final s in weekSessions) s.startedAt.weekday};

  /// Today's finished workouts.
  List<SessionRow> get todaySessions =>
      weekSessions.where((s) => HelperFunctions.isSameDay(s.startedAt, DateTime.now())).toList();

  RoutineSummary? routineById(String? id) => id == null ? null : routines.firstWhereOrNull((r) => r.id == id);

  /// Monday … Sunday of the current week.
  List<PlanDay> get days {
    final monday = HelperFunctions.startOfWeek(DateTime.now());
    final done = doneWeekdays;
    return [
      for (var d = 1; d <= 7; d++)
        PlanDay(
          weekday: d,
          date: monday.add(Duration(days: d - 1)),
          routine: routineById(week[d]),
          done: done.contains(d),
        ),
    ];
  }

  PlanDay get today => days[DateTime.now().weekday - 1];

  /// Plan screen tab: 0 = Week, 1 = Routines.
  final tab = 0.obs;

  /// Planned days that are done this week.
  int get doneCount => days.where((d) => d.routine != null && d.done).length;

  /// The next planned day from today on that isn't done yet.
  PlanDay? get nextUp {
    for (final d in days) {
      if (d.routine != null && !d.done && !d.isPast) return d;
    }
    return null;
  }

  int get plannedCount => days.where((d) => d.routine != null).length;

  /// Weekdays a routine is planned on.
  List<int> daysFor(String routineId) => [
    for (final e in week.entries)
      if (e.value == routineId) e.key,
  ]..sort();

  // ---- actions ----

  Future<void> assign(int weekday, String? routineId) async {
    await _plan.setDay(weekday, routineId);
    final name = routineById(routineId)?.name;
    PLoaders.toast('${Formatters.weekdayLong(weekday)}: ${name ?? 'Rest day'}');
  }

  Future<void> openDay(int weekday) => PDialogs.sheet(AssignDaySheet(weekday: weekday));

  /// Opens the editor for a new routine; when [forWeekday] is set, plans it on that day after saving.
  Future<void> newRoutine({int? forWeekday}) async {
    final id = await RoutineEditorScreen.open();
    if (id != null && forWeekday != null) await assign(forWeekday, id);
  }

  Future<void> editRoutine(String id) => RoutineEditorScreen.open(routineId: id);

  /// Creates the program's routines and puts them on their weekdays (other days become rest).
  /// Existing routines are kept; only the weekly plan is replaced.
  /// Returns true when it was applied.
  Future<bool> applyProgram(Program program) async {
    final ok = await PDialogs.confirm(
      title: 'Use ${program.name}?',
      message:
          'Adds ${program.routines.length} routines and sets your week to them. '
          'Your existing routines are kept.',
      confirmLabel: 'Use program',
      icon: Iconsax.calendar_tick,
    );
    if (!ok) return false;
    await applyProgramNow(program);
    PLoaders.success(title: 'Program added', message: 'Your week is planned');
    return true;
  }

  /// [applyProgram] without asking (tests).
  Future<void> applyProgramNow(Program program) async {
    final planned = <int, String>{};
    for (final r in program.routines) {
      planned[r.weekday] = await _routines.save(name: r.name, items: r.items);
    }
    for (var d = 1; d <= 7; d++) {
      await _plan.setDay(d, planned[d]);
    }
  }
}
