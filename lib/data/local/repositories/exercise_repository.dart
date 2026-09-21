import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';
import 'package:pound/data/local/models/exercise.dart';
import 'package:pound/services/database/database_service.dart';

class ExerciseRepository {
  final DatabaseService _db;

  ExerciseRepository(this._db);

  /// Populates the `exercises` table from the bundled seed JSON on first
  /// launch only. Safe to call on every app start — no-ops once seeded.
  Future<void> ensureSeeded() async {
    final db = await _db.database;
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM exercises')) ?? 0;
    if (count > 0) return;

    final raw = await rootBundle.loadString('assets/data/exercises.json');
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();

    final batch = db.batch();
    for (final json in list) {
      batch.insert('exercises', Exercise.fromSeedJson(json).toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<Exercise>> all() async {
    final db = await _db.database;
    final rows = await db.query('exercises', orderBy: 'name ASC');
    return rows.map(Exercise.fromMap).toList();
  }

  Future<List<Exercise>> search(String query) async {
    final db = await _db.database;
    final rows = await db.query(
      'exercises',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'name ASC',
      limit: 60,
    );
    return rows.map(Exercise.fromMap).toList();
  }

  Future<Exercise?> byId(String id) async {
    final db = await _db.database;
    final rows = await db.query('exercises', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Exercise.fromMap(rows.first);
  }
}
