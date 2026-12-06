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
  final volumeThisWeekKg = 0.0.obs;
  final muscleVolumePercent = <MuscleId, double>{}.obs;
  final upNextRoutine = Rxn<Routine>();
  final routinesCount = 0.obs;
  final historyCount = 0.obs;
  final isLoading = true.obs;

  /// Date-only (midnight) days with a finished session, last 7 calendar
  /// days — drives the Home week strip.
  final recentSessionDays = <DateTime>{}.obs;

  /// Session count per day for the last 14 calendar days (oldest first) —
  /// drives the Home activity heatmap.
  final heatmapCounts = <int>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;

    streakDays.value = await _sessionRepo.currentStreakDays();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = now.subtract(const Duration(days: 7));
    final history = await _sessionRepo.history();
    sessionsThisWeek.value = history.where((s) => s.startedAt.isAfter(weekAgo)).length;

    recentSessionDays
      ..clear()
      ..addAll(history
          .map((s) => DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day))
          .where((d) => !d.isBefore(today.subtract(const Duration(days: 6)))));

    final counts = List<int>.filled(14, 0);
    for (final session in history) {
      final day = DateTime(session.startedAt.year, session.startedAt.month, session.startedAt.day);
      final daysAgo = today.difference(day).inDays;
      if (daysAgo >= 0 && daysAgo < 14) {
        counts[13 - daysAgo]++;
      }
    }
    heatmapCounts.value = counts;

    final recentSets = await _sessionRepo.recentCompletedSets(days: 7);
    final volumeByMuscle = <MuscleId, double>{};
    var totalVolume = 0.0;
    for (final row in recentSets) {
      final exercise = await _exerciseRepo.byId(row['exercise_id'] as String);
      if (exercise == null) continue;
      final volume = (row['weight_kg'] as num).toDouble() * (row['reps'] as int);
      totalVolume += volume;
      for (final muscle in exercise.targetMuscles) {
        volumeByMuscle[muscle] = (volumeByMuscle[muscle] ?? 0) + volume;
      }
    }
    volumeThisWeekKg.value = totalVolume;
    final maxVolume = volumeByMuscle.values.isEmpty
        ? 0.0
        : volumeByMuscle.values.reduce((a, b) => a > b ? a : b);
    muscleVolumePercent.value = {
      for (final entry in volumeByMuscle.entries)
        entry.key: maxVolume == 0 ? 0 : (entry.value / maxVolume) * 100,
    };

    final routines = await _routineRepo.all();
    upNextRoutine.value = routines.isNotEmpty ? routines.first : null;
    routinesCount.value = routines.length;
    historyCount.value = history.length;

    isLoading.value = false;
  }
}
