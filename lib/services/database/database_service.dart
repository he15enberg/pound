import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Opens/migrates the single local sqlite database. GetX-registered as a
/// permanent singleton in main.dart before runApp — every repository takes
/// it as a constructor dependency rather than reaching for a global.
class DatabaseService {
  static const _dbName = 'pound.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE exercises (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            gif_asset TEXT NOT NULL,
            body_parts TEXT NOT NULL,
            equipments TEXT NOT NULL,
            target_muscles TEXT NOT NULL,
            secondary_muscles TEXT NOT NULL,
            instructions TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE routines (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            exercise_ids TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE workout_sessions (
            id TEXT PRIMARY KEY,
            routine_id TEXT,
            name TEXT NOT NULL,
            started_at INTEGER NOT NULL,
            finished_at INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE session_sets (
            id TEXT PRIMARY KEY,
            session_id TEXT NOT NULL,
            exercise_id TEXT NOT NULL,
            set_index INTEGER NOT NULL,
            weight_kg REAL NOT NULL,
            reps INTEGER NOT NULL,
            completed INTEGER NOT NULL,
            FOREIGN KEY (session_id) REFERENCES workout_sessions (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('CREATE INDEX idx_session_sets_session ON session_sets (session_id)');
        await db.execute('CREATE INDEX idx_session_sets_exercise ON session_sets (exercise_id)');
      },
    );
  }
}
