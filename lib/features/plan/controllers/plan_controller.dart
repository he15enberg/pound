import 'dart:async';

import 'package:get/get.dart';

import '../../../common/widgets/dialogs/p_dialogs.dart';
import '../../../common/widgets/loaders.dart';
import '../../../data/models/routine_summary.dart';
import '../../../data/repositories/plan_repository.dart';
import '../../../data/repositories/routine_repository.dart';
import '../../../utils/formatters/formatters.dart';
import '../../../utils/helpers/helper_functions.dart';
import '../../routines/screens/routine_editor_screen.dart';
import '../widgets/assign_day_sheet.dart';

/// One weekday in the plan.
class PlanDay {
  const PlanDay({required this.weekday, required this.date, required this.routine});

  /// 1 (Mon) … 7 (Sun).
  final int weekday;
  final DateTime date;

  /// Null = rest day.
  final RoutineSummary? routine;

  bool get isToday => HelperFunctions.isSameDay(date, DateTime.now());
  bool get isPast => date.isBefore(HelperFunctions.startOfDay(DateTime.now()));
}

/// The weekly plan and the routines library. Lives for the whole app (bottom tab).
class PlanController extends GetxController {
  static PlanController get instance => Get.find();

  final _plan = Get.find<PlanRepository>();
  final _routines = Get.find<RoutineRepository>();

  final week = <int, String>{}.obs;
  final routines = <RoutineSummary>[].obs;
  final loading = true.obs;

  final _subs = <StreamSubscription<dynamic>>[];

  @override
  void onInit() {
    super.onInit();
    _subs
      ..add(_plan.watchWeek().listen(week.assignAll))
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

  RoutineSummary? routineById(String? id) => id == null ? null : routines.firstWhereOrNull((r) => r.id == id);

  /// Monday … Sunday of the current week.
  List<PlanDay> get days {
    final monday = HelperFunctions.startOfWeek(DateTime.now());
    return [
      for (var d = 1; d <= 7; d++)
        PlanDay(
          weekday: d,
          date: monday.add(Duration(days: d - 1)),
          routine: routineById(week[d]),
        ),
    ];
  }

  PlanDay get today => days[DateTime.now().weekday - 1];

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
}
