import 'package:get/get.dart';

import 'data/db/app_database.dart';
import 'data/repositories/exercise_repository.dart';
import 'data/repositories/plan_repository.dart';
import 'data/repositories/routine_repository.dart';
import 'data/repositories/session_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/settings_service.dart';

/// Opens the database and registers the app-wide services, in dependency order.
abstract final class AppBootstrap {
  static Future<void> init() async {
    final db = PoundDatabase.open();
    final exercises = ExerciseRepository(db);
    Get
      ..put<PoundDatabase>(db, permanent: true)
      ..put(exercises, permanent: true)
      ..put(RoutineRepository(db), permanent: true)
      ..put(PlanRepository(db), permanent: true)
      ..put(SessionRepository(db), permanent: true);
    final settings = await SettingsService(SettingsRepository(db)).load();
    Get.put(settings, permanent: true);

    // Fill the exercise library on first launch; every screen can assume it's ready.
    await exercises.ensureSeeded();
  }
}
