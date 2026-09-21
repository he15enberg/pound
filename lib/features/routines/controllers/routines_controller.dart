import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:pound/data/local/models/routine.dart';
import 'package:pound/data/local/repositories/routine_repository.dart';

class RoutinesController extends GetxController {
  final RoutineRepository _repo = Get.find();
  final routines = <Routine>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    routines.value = await _repo.all();
  }

  Future<void> create(String name, List<String> exerciseIds) async {
    final routine = Routine(
      id: const Uuid().v4(),
      name: name,
      exerciseIds: exerciseIds,
      createdAt: DateTime.now(),
    );
    await _repo.save(routine);
    await load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    await load();
  }
}
