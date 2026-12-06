import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../common/widgets/dialogs/p_dialogs.dart';
import '../../../common/widgets/loaders.dart';
import '../../../data/models/exercise.dart';
import '../../../data/models/routine_summary.dart';
import '../../../data/models/weight_unit.dart';
import '../../../data/repositories/exercise_repository.dart';
import '../../../data/repositories/routine_repository.dart';
import '../../../data/services/settings_service.dart';
import '../../../utils/logging/logger.dart';

/// One exercise in the routine being edited.
class EditorItem {
  EditorItem({
    required this.exercise,
    this.sets = RoutineMath.defaultSets,
    this.reps = RoutineMath.defaultReps,
    this.weightKg,
    this.restSeconds = RoutineMath.defaultRest,
  }) : key = UniqueKey();

  final Exercise exercise;
  int sets;
  int reps;

  /// Null = no target weight (bodyweight or not decided).
  double? weightKg;
  int restSeconds;

  /// Stable identity for reordering (the same exercise may appear twice).
  final Key key;

  String get signature => '${exercise.id}:$sets:$reps:${weightKg ?? 0}:$restSeconds';
}

/// Creates or edits a routine: name, exercises in order, and targets per exercise.
class RoutineEditorController extends GetxController {
  RoutineEditorController({this.routineId});

  static RoutineEditorController get instance => Get.find();

  /// Null when creating.
  final String? routineId;

  bool get isNew => routineId == null;

  final _routines = Get.find<RoutineRepository>();
  final _exercises = Get.find<ExerciseRepository>();

  final nameController = TextEditingController();
  final name = ''.obs;
  final items = <EditorItem>[].obs;
  final loading = true.obs;
  final saving = false.obs;

  String _savedSignature = '';

  WeightUnit get unit => SettingsService.instance.value.weightUnit;

  /// New routines need a name and an exercise; existing ones also need a change.
  bool get canSave => name.value.trim().isNotEmpty && items.isNotEmpty && !saving.value && (isNew || isDirty);

  bool get isDirty => _signature != _savedSignature;

  String get _signature => '${name.value.trim()}|${items.map((i) => i.signature).join(',')}';

  int get totalSets => items.fold(0, (n, i) => n + i.sets);

  int get estimatedMinutes => RoutineMath.estimateMinutes(items.map((i) => (sets: i.sets, restSeconds: i.restSeconds)));

  @override
  void onInit() {
    super.onInit();
    nameController.addListener(() => name.value = nameController.text);
    _load();
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }

  Future<void> _load() async {
    try {
      if (routineId != null) {
        final routine = await _routines.byId(routineId!);
        final rows = await _routines.exercisesOf(routineId!);
        final exercises = await _exercises.byIds(rows.map((r) => r.exerciseId).toList());
        final byId = {for (final e in exercises) e.id: e};
        nameController.text = routine?.name ?? '';
        items.assignAll([
          for (final r in rows)
            if (byId[r.exerciseId] != null)
              EditorItem(
                exercise: byId[r.exerciseId]!,
                sets: r.targetSets,
                reps: r.targetReps,
                weightKg: r.targetWeightKg,
                restSeconds: r.restSeconds,
              ),
        ]);
      }
      _savedSignature = _signature;
    } catch (e, st) {
      AppLogger.error('Could not load routine', e, st);
      PLoaders.error(title: 'Could not load routine');
    } finally {
      loading.value = false;
    }
  }

  // ---- exercises ----

  Future<void> addExercises(List<String> ids) async {
    final added = await _exercises.byIds(ids);
    items.addAll(added.map((e) => EditorItem(exercise: e)));
  }

  void removeAt(int i) => items.removeAt(i);

  /// [newIndex] is already adjusted for the removed item.
  void reorder(int oldIndex, int newIndex) {
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
  }

  void _update(int i, void Function(EditorItem it) change) {
    change(items[i]);
    items.refresh();
  }

  void changeSets(int i, int delta) => _update(i, (it) => it.sets = (it.sets + delta).clamp(1, 20));

  void changeReps(int i, int delta) => _update(i, (it) => it.reps = (it.reps + delta).clamp(1, 100));

  void changeWeight(int i, int steps, double stepKg) => _update(i, (it) {
    final next = (it.weightKg ?? 0) + steps * stepKg;
    it.weightKg = next <= 0.001 ? null : next;
  });

  void setWeight(int i, double? kg) => _update(i, (it) => it.weightKg = (kg == null || kg <= 0) ? null : kg);

  void setRest(int i, int seconds) => _update(i, (it) => it.restSeconds = seconds);

  void setRestForAll(int seconds) {
    for (final it in items) {
      it.restSeconds = seconds;
    }
    items.refresh();
  }

  // ---- save / delete ----

  /// Saves and closes the editor, returning the routine id.
  Future<void> save() async {
    if (!canSave) return;
    saving.value = true;
    try {
      final id = await _routines.save(
        id: routineId,
        name: name.value.trim(),
        items: [
          for (final it in items)
            RoutineItem(
              exerciseId: it.exercise.id,
              targetSets: it.sets,
              targetReps: it.reps,
              targetWeightKg: it.weightKg,
              restSeconds: it.restSeconds,
            ),
        ],
      );
      _savedSignature = _signature;
      Get.back(result: id);
      PLoaders.success(title: isNew ? 'Routine created' : 'Routine saved');
    } catch (e, st) {
      AppLogger.error('Could not save routine', e, st);
      PLoaders.error(title: 'Could not save routine');
    } finally {
      saving.value = false;
    }
  }

  Future<void> delete() async {
    if (routineId == null) return;
    final ok = await PDialogs.confirm(
      title: 'Delete routine?',
      message: 'It will be removed from your weekly plan. Past workouts are kept.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok) return;
    await _routines.delete(routineId!);
    _savedSignature = _signature;
    Get.back();
    PLoaders.toast('Routine deleted');
  }

  /// Asks before leaving with unsaved changes. Returns true when it's fine to leave.
  Future<bool> confirmLeave() async {
    if (!isDirty) return true;
    return PDialogs.confirm(
      title: 'Discard changes?',
      message: 'Your changes to this routine will be lost.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      destructive: true,
    );
  }
}
