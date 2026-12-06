import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../utils/constants/asset_strings.dart';
import '../db/app_database.dart';
import '../models/exercise.dart';

class ExerciseRepository {
  ExerciseRepository(this._db);

  final PoundDatabase _db;

  /// Fills the exercise table from the bundled JSON on first launch. No-op once seeded.
  Future<void> ensureSeeded() async {
    if (await _db.exercisesDao.count() > 0) return;
    final raw = await rootBundle.loadString(AppAssets.exercisesJson);
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    await _db.exercisesDao.insertAll([for (final j in list) Exercise.fromSeedJson(j).toCompanion()]);
  }

  Future<List<Exercise>> all() async => (await _db.exercisesDao.all()).map(Exercise.fromRow).toList();

  Future<List<Exercise>> search(String query) async =>
      (await _db.exercisesDao.search(query)).map(Exercise.fromRow).toList();

  Future<Exercise?> byId(String id) async {
    final r = await _db.exercisesDao.byId(id);
    return r == null ? null : Exercise.fromRow(r);
  }
}
