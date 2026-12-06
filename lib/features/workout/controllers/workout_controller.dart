import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../common/widgets/button/p_button.dart';
import '../../../common/widgets/dialogs/p_dialogs.dart';
import '../../../common/widgets/loaders.dart';
import '../../../data/models/set_kind.dart';
import '../../../data/models/weight_unit.dart';
import '../../../data/models/workout.dart';
import '../../../data/models/workout_math.dart';
import '../../../data/repositories/exercise_repository.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../data/services/settings_service.dart';
import '../../../utils/formatters/formatters.dart';
import '../../../utils/logging/logger.dart';
import '../../routines/screens/exercise_picker_screen.dart';
import '../screens/workout_screen.dart';
import '../widgets/workout_summary_sheet.dart';

/// The workout being logged. Lives for the whole app so the mini bar and Today can show it.
///
/// Every change updates memory first (instant UI) and is then written through a serial queue,
/// so nothing is lost if the app is killed and writes never overtake each other.
class WorkoutController extends GetxController {
  static WorkoutController get instance => Get.find();

  final _sessions = Get.find<SessionRepository>();
  final _exercises = Get.find<ExerciseRepository>();

  final workout = Rxn<Workout>();

  /// Ticks every 250 ms while a workout is active (clock, rest bar).
  final now = DateTime.now().obs;

  /// Rest timer: when it ends and how long it was.
  final restEndsAt = Rxn<DateTime>();
  final restTotal = 0.obs;

  Timer? _ticker;
  Future<void> _queue = Future.value();

  /// Workouts left open longer than this ask what to do on the next launch.
  static const staleAfter = Duration(hours: 6);

  bool get isActive => workout.value != null;

  WeightUnit get unit => SettingsService.instance.value.weightUnit;

  Duration get elapsed => workout.value == null ? Duration.zero : now.value.difference(workout.value!.startedAt);

  int get restRemaining {
    final end = restEndsAt.value;
    if (end == null) return 0;
    return (end.difference(now.value).inMilliseconds / 1000).ceil().clamp(0, 3600);
  }

  double get restProgress => restTotal.value <= 0 ? 0 : (restRemaining / restTotal.value).clamp(0, 1);

  @override
  void onInit() {
    super.onInit();
    _restoreActive();
  }

  @override
  void onClose() {
    _ticker?.cancel();
    super.onClose();
  }

  // ---- lifecycle ----

  Future<void> _restoreActive() async {
    try {
      final row = await _sessions.active();
      if (row == null) return;
      final w = await _sessions.load(row.id);
      if (w == null) return;
      _activate(w);
      final last = w.lastActivity ?? w.startedAt;
      if (DateTime.now().difference(last) > staleAfter) {
        // let the intro finish first
        await Future<void>.delayed(const Duration(milliseconds: 2600));
        await _askAboutStale(w);
      }
    } catch (e, st) {
      AppLogger.error('Could not restore workout', e, st);
    }
  }

  Future<void> _askAboutStale(Workout w) async {
    final choice = await PDialogs.choose<String>(
      title: 'Unfinished workout',
      message: '${w.name} from ${Formatters.dayMonth(w.startedAt)} is still open.',
      options: const [
        (label: 'Finish and save', value: 'finish', kind: PButtonKind.primary),
        (label: 'Resume', value: 'resume', kind: PButtonKind.secondary),
        (label: 'Discard', value: 'discard', kind: PButtonKind.danger),
      ],
    );
    if (choice == 'finish') await finish(confirm: false);
    if (choice == 'discard') await discard(confirm: false);
    if (choice == 'resume') open();
  }

  void _activate(Workout w) {
    workout.value = w;
    now.value = DateTime.now();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    WakelockPlus.enable().ignore();
  }

  void _deactivate() {
    _ticker?.cancel();
    _ticker = null;
    workout.value = null;
    restEndsAt.value = null;
    WakelockPlus.disable().ignore();
  }

  void _tick() {
    now.value = DateTime.now();
    final end = restEndsAt.value;
    if (end != null && !now.value.isBefore(end)) {
      restEndsAt.value = null;
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 180), HapticFeedback.heavyImpact);
    }
  }

  /// Starts a workout from [routineId] (or an empty one). If another is running, asks first.
  Future<void> start({String? routineId}) async {
    if (isActive) {
      final choice = await PDialogs.choose<String>(
        title: 'Workout in progress',
        message: '${workout.value!.name} is still running.',
        options: const [
          (label: 'Resume it', value: 'resume', kind: PButtonKind.primary),
          (label: 'Discard it and start new', value: 'new', kind: PButtonKind.danger),
        ],
      );
      if (choice == 'resume') return open();
      if (choice != 'new') return;
      await _sessions.discard(workout.value!.id);
      _deactivate();
    }
    try {
      final id = routineId == null ? await _sessions.startEmpty() : await _sessions.startFromRoutine(routineId);
      final w = await _sessions.load(id);
      if (w == null) return;
      _activate(w);
      HapticFeedback.mediumImpact();
      open();
    } catch (e, st) {
      AppLogger.error('Could not start workout', e, st);
      PLoaders.error(title: 'Could not start workout');
    }
  }

  /// Shows the workout screen.
  void open() {
    if (!isActive) return;
    if (Get.currentRoute == WorkoutScreen.route) return;
    Get.to(() => const WorkoutScreen(), routeName: WorkoutScreen.route, transition: Transition.downToUp);
  }

  // ---- write-through ----

  void _persist(Future<void> Function() op) {
    _queue = _queue.then((_) => op()).catchError((Object e, StackTrace st) {
      AppLogger.error('Could not save workout change', e, st);
    });
  }

  void _changed() => workout.refresh();

  Workout get _w => workout.value!;

  void _saveSet(WorkoutExercise e, WorkoutSet s) {
    final index = e.sets.indexOf(s);
    final id = _w.id;
    _persist(() => _sessions.saveSet(id, e, s, index));
  }

  // ---- sets ----

  void toggleSet(WorkoutExercise e, WorkoutSet s) {
    s.completed = !s.completed;
    s.completedAt = s.completed ? DateTime.now() : null;
    _changed();
    _saveSet(e, s);
    if (s.completed) {
      HapticFeedback.mediumImpact();
      if (e.restSeconds > 0) startRest(e.restSeconds);
    } else {
      HapticFeedback.selectionClick();
    }
  }

  /// [value] is in the user's unit.
  void setWeight(WorkoutExercise e, WorkoutSet s, double value) {
    s.weightKg = Formatters.toKg(value, unit);
    _changed();
    _saveSet(e, s);
  }

  void setReps(WorkoutExercise e, WorkoutSet s, int reps) {
    s.reps = reps;
    _changed();
    _saveSet(e, s);
  }

  void setKind(WorkoutExercise e, WorkoutSet s, SetKind kind) {
    s.kind = kind;
    _changed();
    _saveSet(e, s);
  }

  /// Fills a set with last time's values for that position.
  void copyPrevious(WorkoutExercise e, WorkoutSet s, PrevSet prev) {
    s
      ..weightKg = prev.weightKg
      ..reps = prev.reps;
    _changed();
    _saveSet(e, s);
    HapticFeedback.selectionClick();
  }

  void addSet(WorkoutExercise e) {
    final v = WorkoutMath.nextSet(e);
    final s = WorkoutSet(id: _sessions.newId(), weightKg: v.weightKg, reps: v.reps);
    e.sets.add(s);
    _changed();
    _saveSet(e, s);
    HapticFeedback.selectionClick();
  }

  void deleteSet(WorkoutExercise e, WorkoutSet s) {
    e.sets.remove(s);
    _changed();
    final ids = e.sets.map((x) => x.id).toList();
    _persist(() async {
      await _sessions.deleteSet(s.id);
      await _sessions.reindexSets(ids);
    });
  }

  // ---- exercises ----

  Future<void> addExercises() async {
    final ids = await ExercisePickerScreen.open(alreadyAdded: _w.exercises.map((e) => e.exercise.id).toSet());
    if (ids == null || ids.isEmpty || !isActive) return;
    final exercises = await _exercises.byIds(ids);
    for (final ex in exercises) {
      final we = await _sessions.addExercise(_w.id, ex, position: _w.exercises.length);
      _w.exercises.add(we);
    }
    _changed();
  }

  Future<void> swapExercise(WorkoutExercise e) async {
    final ids = await ExercisePickerScreen.open(single: true);
    if (ids == null || ids.isEmpty || !isActive) return;
    final ex = (await _exercises.byIds(ids)).firstOrNull;
    if (ex == null) return;
    final index = _w.exercises.indexOf(e);
    if (index < 0) return;
    await _queue;
    await _sessions.removeExercise(e.id);
    final replacement = await _sessions.addExercise(
      _w.id,
      ex,
      position: index,
      setCount: e.sets.length.clamp(1, 20),
      restSeconds: e.restSeconds,
    );
    _w.exercises[index] = replacement;
    await _sessions.reorderExercises(_w.exercises.map((x) => x.id).toList());
    _changed();
  }

  Future<void> removeExercise(WorkoutExercise e) async {
    if (e.doneCount > 0) {
      final ok = await PDialogs.confirm(
        title: 'Remove exercise?',
        message: '${e.doneCount} logged set${e.doneCount == 1 ? '' : 's'} will be removed.',
        confirmLabel: 'Remove',
        destructive: true,
      );
      if (!ok) return;
    }
    _w.exercises.remove(e);
    _changed();
    final ids = _w.exercises.map((x) => x.id).toList();
    _persist(() async {
      await _sessions.removeExercise(e.id);
      await _sessions.reorderExercises(ids);
    });
  }

  void moveExercise(WorkoutExercise e, int delta) {
    final list = _w.exercises;
    final from = list.indexOf(e);
    final to = from + delta;
    if (from < 0 || to < 0 || to >= list.length) return;
    list
      ..removeAt(from)
      ..insert(to, e);
    _changed();
    final ids = list.map((x) => x.id).toList();
    _persist(() => _sessions.reorderExercises(ids));
  }

  void setRest(WorkoutExercise e, int seconds) {
    e.restSeconds = seconds;
    _changed();
    _persist(() => _sessions.setRest(e.id, seconds));
  }

  void setNote(WorkoutExercise e, String? note) {
    e.notes = (note == null || note.trim().isEmpty) ? null : note.trim();
    _changed();
    _persist(() => _sessions.setNote(e.id, e.notes));
  }

  // ---- rest timer ----

  void startRest(int seconds) {
    restTotal.value = seconds;
    restEndsAt.value = DateTime.now().add(Duration(seconds: seconds));
    now.value = DateTime.now();
  }

  void adjustRest(int deltaSeconds) {
    final end = restEndsAt.value;
    if (end == null) return;
    final next = end.add(Duration(seconds: deltaSeconds));
    if (!next.isAfter(DateTime.now())) return skipRest();
    restEndsAt.value = next;
    restTotal.value = (restTotal.value + deltaSeconds).clamp(1, 3600);
    HapticFeedback.selectionClick();
  }

  void skipRest() {
    restEndsAt.value = null;
    HapticFeedback.selectionClick();
  }

  // ---- finish / discard ----

  Future<void> finish({bool confirm = true}) async {
    if (!isActive) return;
    final w = _w;
    final done = w.completedSets;
    if (done == 0) {
      final ok = await PDialogs.confirm(
        title: 'No sets logged',
        message: 'Tick at least one set to save this workout. Discard it instead?',
        confirmLabel: 'Discard workout',
        cancelLabel: 'Keep going',
        destructive: true,
        icon: Iconsax.warning_2,
      );
      if (ok) await discard(confirm: false);
      return;
    }
    if (confirm) {
      final open = w.totalSets - done;
      final ok = await PDialogs.confirm(
        title: 'Finish workout?',
        message: open == 0
            ? 'All $done sets logged. Nice work.'
            : '$open set${open == 1 ? '' : 's'} not ticked. Unticked sets won\'t be saved.',
        confirmLabel: 'Finish workout',
        cancelLabel: 'Keep going',
        icon: Iconsax.tick_circle,
      );
      if (!ok) return;
    }
    try {
      await _queue;
      final summary = await _sessions.finish(w);
      _closeScreen();
      _deactivate();
      HapticFeedback.heavyImpact();
      await PDialogs.sheet(WorkoutSummarySheet(summary: summary, unit: unit));
    } catch (e, st) {
      AppLogger.error('Could not finish workout', e, st);
      PLoaders.error(title: 'Could not save workout');
    }
  }

  Future<void> discard({bool confirm = true}) async {
    if (!isActive) return;
    if (confirm) {
      final ok = await PDialogs.confirm(
        title: 'Discard workout?',
        message: 'All sets in this workout will be deleted.',
        confirmLabel: 'Discard workout',
        cancelLabel: 'Keep going',
        destructive: true,
      );
      if (!ok) return;
    }
    final id = _w.id;
    await _queue;
    await _sessions.discard(id);
    _closeScreen();
    _deactivate();
    PLoaders.toast('Workout discarded');
  }

  void _closeScreen() {
    if (Get.currentRoute == WorkoutScreen.route) Get.back();
  }
}
