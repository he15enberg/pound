import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pound/app.dart';
import 'package:pound/data/local/repositories/exercise_repository.dart';
import 'package:pound/data/local/repositories/routine_repository.dart';
import 'package:pound/data/local/repositories/session_repository.dart';
import 'package:pound/services/database/database_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = Get.put(DatabaseService(), permanent: true);
  final exerciseRepo = Get.put(ExerciseRepository(db), permanent: true);
  Get.put(RoutineRepository(db), permanent: true);
  Get.put(SessionRepository(db), permanent: true);

  // Populate the exercises table from the bundled seed JSON on first launch.
  // Every screen below can assume the table is ready by the time it queries.
  await exerciseRepo.ensureSeeded();

  runApp(const PoundApp());
}
