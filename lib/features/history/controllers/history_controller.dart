import 'package:get/get.dart';
import 'package:pound/data/local/models/personal_record.dart';
import 'package:pound/data/local/models/workout_session.dart';
import 'package:pound/data/local/repositories/exercise_repository.dart';
import 'package:pound/data/local/repositories/session_repository.dart';

class HistoryController extends GetxController {
  final SessionRepository _sessionRepo = Get.find();
  final ExerciseRepository _exerciseRepo = Get.find();

  final sessions = <WorkoutSession>[].obs;
  final personalRecords = <PersonalRecord>[].obs;
  final exerciseNames = <String, String>{}.obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    sessions.value = await _sessionRepo.history();
    personalRecords.value = await _sessionRepo.personalRecords();

    final ids = personalRecords.map((p) => p.exerciseId).toSet();
    for (final id in ids) {
      final exercise = await _exerciseRepo.byId(id);
      if (exercise != null) exerciseNames[id] = exercise.name;
    }
    isLoading.value = false;
  }
}
