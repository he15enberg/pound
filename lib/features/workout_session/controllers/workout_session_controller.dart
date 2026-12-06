import 'dart:async';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:pound/data/local/models/exercise.dart';
import 'package:pound/data/local/models/set_entry.dart';
import 'package:pound/data/local/repositories/exercise_repository.dart';
import 'package:pound/data/local/repositories/session_repository.dart';

const _defaultRestSeconds = 90;
const _uuid = Uuid();

class WorkoutSessionController extends GetxController {
  final SessionRepository _sessionRepo = Get.find();
  final ExerciseRepository _exerciseRepo = Get.find();

  final String routineName;
  final List<String> exerciseIds;
  final String? resumeSessionId;

  WorkoutSessionController({
    required this.routineName,
    required this.exerciseIds,
    this.resumeSessionId,
  });

  String? sessionId;
  final exercises = <Exercise>[].obs;
  final currentExerciseIndex = 0.obs;
  final setsByExercise = <String, RxList<SetEntry>>{};
  final isLoading = true.obs;

  final restSecondsRemaining = 0.obs;
  Timer? _restTimer;

  Exercise? get currentExercise =>
      exercises.isEmpty ? null : exercises[currentExerciseIndex.value];

  @override
  void onInit() {
    super.onInit();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    if (resumeSessionId != null) {
      sessionId = resumeSessionId;
    } else {
      final session = await _sessionRepo.startSession(name: routineName);
      sessionId = session.id;
    }

    for (final id in exerciseIds) {
      final exercise = await _exerciseRepo.byId(id);
      if (exercise == null) continue;
      exercises.add(exercise);
      setsByExercise[exercise.id] = <SetEntry>[].obs;

      final existing =
          resumeSessionId == null ? <SetEntry>[] : await _sessionRepo.setsForSession(sessionId!, exercise.id);
      if (existing.isNotEmpty) {
        setsByExercise[exercise.id]!.addAll(existing);
      } else {
        await _seedSetsFor(exercise);
      }
    }
    isLoading.value = false;
  }

  Future<void> _seedSetsFor(Exercise exercise) async {
    final last = await _sessionRepo.lastSetForExercise(exercise.id);
    final list = setsByExercise[exercise.id]!;
    for (var i = 0; i < 3; i++) {
      list.add(SetEntry(
        id: _uuid.v4(),
        sessionId: sessionId!,
        exerciseId: exercise.id,
        setIndex: i,
        weightKg: last?.weightKg ?? 0,
        reps: last?.reps ?? 0,
        completed: false,
      ));
    }
  }

  void addSet(String exerciseId) {
    final list = setsByExercise[exerciseId]!;
    final prev = list.isNotEmpty ? list.last : null;
    list.add(SetEntry(
      id: _uuid.v4(),
      sessionId: sessionId!,
      exerciseId: exerciseId,
      setIndex: list.length,
      weightKg: prev?.weightKg ?? 0,
      reps: prev?.reps ?? 0,
      completed: false,
    ));
  }

  Future<void> updateSet(String exerciseId, int index, {double? weightKg, int? reps}) async {
    final list = setsByExercise[exerciseId]!;
    final updated = list[index].copyWith(weightKg: weightKg, reps: reps);
    list[index] = updated;
    await _sessionRepo.upsertSet(updated);
  }

  Future<void> toggleComplete(String exerciseId, int index) async {
    final list = setsByExercise[exerciseId]!;
    final updated = list[index].copyWith(completed: !list[index].completed);
    list[index] = updated;
    await _sessionRepo.upsertSet(updated);
    if (updated.completed) _startRestTimer();
  }

  void nextExercise() {
    if (currentExerciseIndex.value < exercises.length - 1) {
      currentExerciseIndex.value++;
    }
  }

  void previousExercise() {
    if (currentExerciseIndex.value > 0) currentExerciseIndex.value--;
  }

  void _startRestTimer({int seconds = _defaultRestSeconds}) {
    _restTimer?.cancel();
    restSecondsRemaining.value = seconds;
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (restSecondsRemaining.value <= 0) {
        timer.cancel();
        return;
      }
      restSecondsRemaining.value--;
    });
  }

  Future<void> finish() async {
    _restTimer?.cancel();
    if (sessionId != null) await _sessionRepo.finishSession(sessionId!);
  }

  @override
  void onClose() {
    _restTimer?.cancel();
    super.onClose();
  }
}
