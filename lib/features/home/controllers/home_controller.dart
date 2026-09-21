import 'package:get/get.dart';
import 'package:pound/data/local/models/routine.dart';
import 'package:pound/data/local/repositories/exercise_repository.dart';
import 'package:pound/data/local/repositories/routine_repository.dart';
import 'package:pound/data/local/repositories/session_repository.dart';
import 'package:pound/utils/constants/muscles.dart';

class HomeController extends GetxController {
  final SessionRepository _sessionRepo = Get.find();
  final ExerciseRepository _exerciseRepo = Get.find();
  final RoutineRepository _routineRepo = Get.find();

  final streakDays = 0.obs;
  final sessionsThisWeek = 0.obs;
  final muscleVolumePercent = <MuscleId, double>{}.obs;
  final upNextRoutine = Rxn<Routine>();
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;

    streakDays.value = await _sessionRepo.currentStreakDays();

    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final history = await _sessionRepo.history();
    sessionsThisWeek.value = history.where((s) => s.startedAt.isAfter(weekAgo)).length;

    final recentSets = await _sessionRepo.recentCompletedSets(days: 7);
    final volumeByMuscle = <MuscleId, double>{};
    for (final row in recentSets) {
      final exercise = await _exerciseRepo.byId(row['exercise_id'] as String);
      if (exercise == null) continue;
      final volume = (row['weight_kg'] as num).toDouble() * (row['reps'] as int);
      for (final muscle in exercise.targetMuscles) {
        volumeByMuscle[muscle] = (volumeByMuscle[muscle] ?? 0) + volume;
      }
    }
    final maxVolume = volumeByMuscle.values.isEmpty
        ? 0.0
        : volumeByMuscle.values.reduce((a, b) => a > b ? a : b);
    muscleVolumePercent.value = {
      for (final entry in volumeByMuscle.entries)
        entry.key: maxVolume == 0 ? 0 : (entry.value / maxVolume) * 100,
    };

    final routines = await _routineRepo.all();
    upNextRoutine.value = routines.isNotEmpty ? routines.first : null;

    isLoading.value = false;
  }
}
