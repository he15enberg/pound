import 'package:get/get.dart';
import 'package:pound/data/local/models/exercise.dart';
import 'package:pound/data/local/repositories/exercise_repository.dart';

class ExerciseLibraryController extends GetxController {
  final ExerciseRepository _repo = Get.find();

  final exercises = <Exercise>[].obs;
  final query = ''.obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    isLoading.value = true;
    exercises.value = await _repo.all();
    isLoading.value = false;
  }

  Future<void> search(String value) async {
    query.value = value;
    if (value.trim().isEmpty) {
      exercises.value = await _repo.all();
    } else {
      exercises.value = await _repo.search(value.trim());
    }
  }
}
