import 'package:sqflite/sqflite.dart';
import 'package:pound/data/local/models/routine.dart';
import 'package:pound/services/database/database_service.dart';

class RoutineRepository {
  final DatabaseService _db;

  RoutineRepository(this._db);

  Future<List<Routine>> all() async {
    final db = await _db.database;
    final rows = await db.query('routines', orderBy: 'created_at DESC');
    return rows.map(Routine.fromMap).toList();
  }

  Future<Routine?> byId(String id) async {
    final db = await _db.database;
    final rows = await db.query('routines', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Routine.fromMap(rows.first);
  }

  Future<void> save(Routine routine) async {
    final db = await _db.database;
    await db.insert('routines', routine.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('routines', where: 'id = ?', whereArgs: [id]);
  }
}
