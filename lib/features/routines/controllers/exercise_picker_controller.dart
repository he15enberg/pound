import 'package:get/get.dart';

import '../../../core/equipment.dart';
import '../../../core/muscles.dart';
import '../../../data/models/exercise.dart';
import '../../../data/repositories/exercise_repository.dart';

/// Search and filter the exercise library; pick several in order.
class ExercisePickerController extends GetxController {
  ExercisePickerController({this.alreadyAdded = const {}, this.single = false});

  /// Pick one: tapping an exercise returns it straight away (used for "swap").
  final bool single;

  static ExercisePickerController get instance => Get.find();

  /// Exercises already in the routine (shown as "Added").
  final Set<String> alreadyAdded;

  final _repo = Get.find<ExerciseRepository>();

  final loading = true.obs;
  final query = ''.obs;
  final muscle = Rxn<MuscleGroup>();
  final equipment = Rxn<EquipmentGroup>();
  final results = <Exercise>[].obs;

  /// Picked ids in the order they were tapped.
  final selected = <String>[].obs;

  List<Exercise> _all = const [];

  @override
  void onInit() {
    super.onInit();
    debounce(query, (_) => _filter(), time: const Duration(milliseconds: 120));
    everAll([muscle, equipment], (_) => _filter());
    _load();
  }

  Future<void> _load() async {
    _all = await _repo.all();
    _filter();
    loading.value = false;
  }

  void _filter() {
    final words = query.value.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final m = muscle.value, eq = equipment.value;
    results.assignAll(
      _all.where((e) {
        if (m != null && !e.targetMuscles.any(m.muscles.contains)) return false;
        if (eq != null && !eq.matches(e.equipments)) return false;
        if (words.isEmpty) return true;
        final name = e.name.toLowerCase();
        return words.every(name.contains);
      }),
    );
  }

  void toggle(String id) {
    if (alreadyAdded.contains(id)) return;
    if (single) return Get.back(result: [id]);
    selected.contains(id) ? selected.remove(id) : selected.add(id);
  }

  /// 1-based pick order, or 0 when not picked.
  int orderOf(String id) => selected.indexOf(id) + 1;

  void done() => Get.back(result: selected.toList());
}
