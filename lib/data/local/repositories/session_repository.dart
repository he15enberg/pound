import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import 'package:pound/data/local/models/personal_record.dart';
import 'package:pound/data/local/models/set_entry.dart';
import 'package:pound/data/local/models/workout_session.dart';
import 'package:pound/services/database/database_service.dart';

class SessionRepository {
  final DatabaseService _db;
  static const _uuid = Uuid();

  SessionRepository(this._db);

  Future<WorkoutSession> startSession({required String name, String? routineId}) async {
    final db = await _db.database;
    final session = WorkoutSession(
      id: _uuid.v4(),
      name: name,
      routineId: routineId,
      startedAt: DateTime.now(),
    );
    await db.insert('workout_sessions', session.toMap());
    return session;
  }

  Future<void> finishSession(String sessionId) async {
    final db = await _db.database;
    await db.update(
      'workout_sessions',
      {'finished_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  /// Insert or update a set by (session, exercise, index) — the workout
  /// session screen calls this on every field edit and every checkbox
  /// toggle, so it must be idempotent rather than always-append.
  Future<SetEntry> upsertSet(SetEntry entry) async {
    final db = await _db.database;
    final existing = await db.query(
      'session_sets',
      where: 'session_id = ? AND exercise_id = ? AND set_index = ?',
      whereArgs: [entry.sessionId, entry.exerciseId, entry.setIndex],
      limit: 1,
    );
    final id = existing.isEmpty ? entry.id : existing.first['id'] as String;
    final toSave = SetEntry(
      id: id,
      sessionId: entry.sessionId,
      exerciseId: entry.exerciseId,
      setIndex: entry.setIndex,
      weightKg: entry.weightKg,
      reps: entry.reps,
      completed: entry.completed,
    );
    await db.insert('session_sets', toSave.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    return toSave;
  }

  Future<List<SetEntry>> setsForSession(String sessionId, String exerciseId) async {
    final db = await _db.database;
    final rows = await db.query(
      'session_sets',
      where: 'session_id = ? AND exercise_id = ?',
      whereArgs: [sessionId, exerciseId],
      orderBy: 'set_index ASC',
    );
    return rows.map(SetEntry.fromMap).toList();
  }

  /// The most recent completed set logged for this exercise, from any
  /// earlier finished session — what "auto-fill previous performance"
  /// reads from.
  Future<SetEntry?> lastSetForExercise(String exerciseId) async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT ss.* FROM session_sets ss
      INNER JOIN workout_sessions ws ON ws.id = ss.session_id
      WHERE ss.exercise_id = ? AND ss.completed = 1 AND ws.finished_at IS NOT NULL
      ORDER BY ws.finished_at DESC, ss.set_index DESC
      LIMIT 1
    ''', [exerciseId]);
    if (rows.isEmpty) return null;
    return SetEntry.fromMap(rows.first);
  }

  /// The most recent unfinished session, if any — what the nav shell's
  /// raised center button uses to decide Start vs. Resume state.
  Future<WorkoutSession?> activeSession() async {
    final db = await _db.database;
    final rows = await db.query(
      'workout_sessions',
      where: 'finished_at IS NULL',
      orderBy: 'started_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return WorkoutSession.fromMap(rows.first);
  }

  /// Distinct exercise ids already logged for a session, in first-logged
  /// order — used to resume a freestyle session that has no routine id.
  Future<List<String>> exerciseIdsForSession(String sessionId) async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT exercise_id, MIN(rowid) AS first_row
      FROM session_sets
      WHERE session_id = ?
      GROUP BY exercise_id
      ORDER BY first_row ASC
    ''', [sessionId]);
    return rows.map((r) => r['exercise_id'] as String).toList();
  }

  Future<List<WorkoutSession>> history() async {
    final db = await _db.database;
    final rows = await db.query(
      'workout_sessions',
      where: 'finished_at IS NOT NULL',
      orderBy: 'started_at DESC',
    );
    return rows.map(WorkoutSession.fromMap).toList();
  }

  /// Best completed weight per exercise, with the reps and date it happened.
  Future<List<PersonalRecord>> personalRecords() async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT ss.exercise_id, ss.weight_kg, ss.reps, ws.started_at
      FROM session_sets ss
      INNER JOIN workout_sessions ws ON ws.id = ss.session_id
      WHERE ss.completed = 1
      GROUP BY ss.exercise_id
      HAVING ss.weight_kg = MAX(ss.weight_kg)
      ORDER BY ws.started_at DESC
    ''');
    return rows.map(PersonalRecord.fromRow).toList();
  }

  /// Raw (exercise_id, weight_kg, reps) rows for completed sets in the last
  /// [days] days — the home dashboard aggregates these into
  /// weekly-volume-per-muscle using the exercises table's muscle mapping,
  /// which lives in Dart, not SQL (muscles are JSON-encoded per exercise).
  Future<List<Map<String, Object?>>> recentCompletedSets({int days = 7}) async {
    final db = await _db.database;
    final since = DateTime.now().subtract(Duration(days: days)).millisecondsSinceEpoch;
    return db.rawQuery('''
      SELECT ss.exercise_id, ss.weight_kg, ss.reps
      FROM session_sets ss
      INNER JOIN workout_sessions ws ON ws.id = ss.session_id
      WHERE ss.completed = 1 AND ws.started_at >= ?
    ''', [since]);
  }

  Future<int> currentStreakDays() async {
    final db = await _db.database;
    final rows = await db.query(
      'workout_sessions',
      columns: ['started_at'],
      where: 'finished_at IS NOT NULL',
      orderBy: 'started_at DESC',
    );
    if (rows.isEmpty) return 0;

    final days = rows
        .map((r) => DateTime.fromMillisecondsSinceEpoch(r['started_at'] as int))
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    var streak = 0;
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    for (final day in days) {
      final diff = cursor.difference(day).inDays;
      if (diff == 0 || diff == 1) {
        streak++;
        cursor = day;
      } else {
        break;
      }
    }
    return streak;
  }
}
