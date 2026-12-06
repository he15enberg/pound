import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../utils/constants/asset_strings.dart';
import '../db/app_database.dart';
import '../models/exercise.dart';

class ExerciseRepository {
  ExerciseRepository(this._db);

  final PoundDatabase _db;

  Future<void>? _seeding;

  /// Fills the exercise table from the bundled JSON on first launch. No-op once seeded; safe to call often.
  Future<void> ensureSeeded() => _seeding ??= _seed();

  Future<void> _seed() async {
    if (await _db.exercisesDao.count() > 0) return;
    final raw = await rootBundle.loadString(AppAssets.exercisesJson);
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    await _db.exercisesDao.insertAll([for (final j in list) Exercise.fromSeedJson(j).toCompanion()]);
  }

  List<Exercise>? _all;

  /// The whole library (about 1,500), sorted by name. Loaded once and kept in memory.
  Future<List<Exercise>> all() async {
    await ensureSeeded();
    return _all ??= (await _db.exercisesDao.all()).map(Exercise.fromRow).toList();
  }

  /// Exercises by id, in the order given (unknown ids are skipped).
  Future<List<Exercise>> byIds(List<String> ids) async {
    final map = {for (final e in await all()) e.id: e};
    return [for (final id in ids) ?map[id]];
  }

  Future<List<Exercise>> search(String query) async =>
      (await _db.exercisesDao.search(query)).map(Exercise.fromRow).toList();

  Future<Exercise?> byId(String id) async {
    final r = await _db.exercisesDao.byId(id);
    return r == null ? null : Exercise.fromRow(r);
  }
}
