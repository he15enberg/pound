import 'package:get/get.dart';

import 'data/db/app_database.dart';
import 'data/repositories/exercise_repository.dart';
import 'data/repositories/plan_repository.dart';
import 'data/repositories/routine_repository.dart';
import 'data/repositories/session_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/settings_service.dart';
import 'utils/logging/logger.dart';

/// App startup, in two parts so the intro can start as early as possible.
abstract final class AppBootstrap {
  /// Must finish before the first frame: opens the database, registers repositories, loads settings
  /// (the theme depends on them). Fast: no big reads.
  static Future<void> init() async {
    final db = PoundDatabase.open();
    Get
      ..put<PoundDatabase>(db, permanent: true)
      ..put(ExerciseRepository(db), permanent: true)
      ..put(RoutineRepository(db), permanent: true)
      ..put(PlanRepository(db), permanent: true)
      ..put(SessionRepository(db, Get.find<ExerciseRepository>()), permanent: true);
    final settings = await SettingsService(SettingsRepository(db)).load();
    Get.put(settings, permanent: true);
  }

  /// Runs while the intro plays: fills the exercise library on first launch and warms its cache.
  /// Never throws; the intro waits for it before revealing the app.
  static Future<void> warmUp() async {
    try {
      await Get.find<ExerciseRepository>().all();
    } catch (e, st) {
      AppLogger.error('Warm-up failed', e, st);
    }
  }
}
