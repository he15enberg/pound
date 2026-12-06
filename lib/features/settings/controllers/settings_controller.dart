import 'package:get/get.dart';

import '../../../data/models/weight_unit.dart';
import '../../../data/services/settings_service.dart';

/// Reads and changes app preferences. Every change is saved straight away.
class SettingsController extends GetxController {
  static SettingsController get instance => Get.find();

  SettingsService get _service => SettingsService.instance;

  Rx<AppSettings> get settings => _service.settings;

  Future<void> setThemeMode(String mode) => _service.update((s) => s.copyWith(themeMode: mode));

  Future<void> setWeightUnit(WeightUnit unit) => _service.update((s) => s.copyWith(weightUnit: unit));
}
