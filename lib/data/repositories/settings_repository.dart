import 'dart:convert';

import '../db/app_database.dart';

/// Setting keys. Values are stored as JSON.
abstract final class SettingKeys {
  static const onboardingCompleted = 'onboarding_completed';
  static const userName = 'user_name';
  static const themeMode = 'theme_mode'; // system | light | dark
  static const weightUnit = 'weight_unit'; // kg | lb
  static const restSeconds = 'rest_seconds';
  static const workoutReminders = 'workout_reminders';
}

/// Typed settings with defaults.
class SettingsRepository {
  SettingsRepository(this._db);

  final PoundDatabase _db;

  Future<bool> getBool(String key, {bool fallback = false}) async =>
      _decode<bool>(await _db.settingsDao.read(key)) ?? fallback;

  Future<void> setBool(String key, {required bool value}) => _db.settingsDao.write(key, jsonEncode(value));

  Future<int?> getInt(String key) async => _decode<int>(await _db.settingsDao.read(key));

  Future<void> setInt(String key, int value) => _db.settingsDao.write(key, jsonEncode(value));

  Future<String?> getString(String key) async => _decode<String>(await _db.settingsDao.read(key));

  Future<void> setString(String key, String? value) =>
      value == null ? _db.settingsDao.remove(key) : _db.settingsDao.write(key, jsonEncode(value));

  static T? _decode<T>(String? raw) {
    if (raw == null) return null;
    final v = jsonDecode(raw);
    return v is T ? v : null;
  }
}
