import 'package:get/get.dart';

import '../../utils/constants/constants.dart';
import '../models/weight_unit.dart';
import '../repositories/settings_repository.dart';

/// App preferences and flags, as one immutable value.
class AppSettings {
  const AppSettings({
    this.onboardingCompleted = false,
    this.userName,
    this.themeMode = 'system',
    this.weightUnit = WeightUnit.kg,
    this.restSeconds = AppConstants.defaultRestSeconds,
    this.workoutReminders = false,
  });

  final bool onboardingCompleted;
  final String? userName;

  /// system | light | dark
  final String themeMode;
  final WeightUnit weightUnit;

  /// Default rest between sets.
  final int restSeconds;

  /// Remind on planned workout days.
  final bool workoutReminders;

  static const _unset = Object();

  AppSettings copyWith({
    bool? onboardingCompleted,
    Object? userName = _unset,
    String? themeMode,
    WeightUnit? weightUnit,
    int? restSeconds,
    bool? workoutReminders,
  }) => AppSettings(
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    userName: identical(userName, _unset) ? this.userName : userName as String?,
    themeMode: themeMode ?? this.themeMode,
    weightUnit: weightUnit ?? this.weightUnit,
    restSeconds: restSeconds ?? this.restSeconds,
    workoutReminders: workoutReminders ?? this.workoutReminders,
  );
}

/// Holds [AppSettings] reactively for controllers and persists every change.
class SettingsService extends GetxService {
  SettingsService(this._repo);

  static SettingsService get instance => Get.find();

  final SettingsRepository _repo;
  final settings = const AppSettings().obs;

  AppSettings get value => settings.value;

  Future<SettingsService> load() async {
    settings.value = AppSettings(
      onboardingCompleted: await _repo.getBool(SettingKeys.onboardingCompleted),
      userName: await _repo.getString(SettingKeys.userName),
      themeMode: await _repo.getString(SettingKeys.themeMode) ?? 'system',
      weightUnit: WeightUnit.fromName(await _repo.getString(SettingKeys.weightUnit)),
      restSeconds: await _repo.getInt(SettingKeys.restSeconds) ?? AppConstants.defaultRestSeconds,
      workoutReminders: await _repo.getBool(SettingKeys.workoutReminders),
    );
    return this;
  }

  /// Applies [change] and saves the result.
  Future<void> update(AppSettings Function(AppSettings s) change) async {
    final s = change(settings.value);
    settings.value = s;
    await _save(s);
  }

  Future<void> _save(AppSettings s) async {
    await _repo.setBool(SettingKeys.onboardingCompleted, value: s.onboardingCompleted);
    await _repo.setString(SettingKeys.userName, s.userName);
    await _repo.setString(SettingKeys.themeMode, s.themeMode);
    await _repo.setString(SettingKeys.weightUnit, s.weightUnit.name);
    await _repo.setInt(SettingKeys.restSeconds, s.restSeconds);
    await _repo.setBool(SettingKeys.workoutReminders, value: s.workoutReminders);
  }
}
