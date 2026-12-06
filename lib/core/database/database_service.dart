import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Single entry point for all SQLite access in the app.
///
/// Repositories never touch sqflite directly; they go through this service.
class DatabaseService {
  static const _dbName = 'feedback_app.db';
  static const _dbVersion = 2;

  static const deviceOwnerTable = 'device_owner';
  static const feedbackUsersTable = 'feedback_users';
  static const feedbackTable = 'feedback';
  static const feedbackMediaTable = 'feedback_media';

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await _createV1Tables(db);
        await _createV2Tables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createV2Tables(db);
      },
    );
  }

  Future<void> _createV2Tables(Database db) async {
    await db.execute('''
      CREATE TABLE $feedbackTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES $feedbackUsersTable(id),
        owner_name TEXT,
        owner_email TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        user_device TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $feedbackMediaTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        feedback_id INTEGER NOT NULL
          REFERENCES $feedbackTable(id) ON DELETE CASCADE,
        type TEXT NOT NULL,
        file_name TEXT NOT NULL,
        uri TEXT NOT NULL,
        display_path TEXT NOT NULL
      )
    ''');
  }

  /// Saves a feedback user, their feedback and its media in one transaction.
  /// Returns the new feedback id.
  Future<int> insertFeedback({
    required Map<String, Object?> user,
    required Map<String, Object?> feedback,
    required List<Map<String, Object?>> media,
  }) async {
    final db = await database;
    return db.transaction((txn) async {
      final userId = await txn.insert(feedbackUsersTable, user);
      final feedbackId = await txn.insert(feedbackTable, {
        ...feedback,
        'user_id': userId,
      });
      for (final item in media) {
        await txn.insert(feedbackMediaTable, {
          ...item,
          'feedback_id': feedbackId,
        });
      }
      return feedbackId;
    });
  }

  /// All feedback rows joined with their user, oldest first. User columns are
  /// prefixed with `user_`.
  Future<List<Map<String, Object?>>> queryFeedbackWithUsers() async {
    final db = await database;
    return db.rawQuery('''
      SELECT f.*,
             u.name AS user_name,
             u.email AS user_email,
             u.contact AS user_contact,
             u.created_at AS user_created_at
      FROM $feedbackTable f
      JOIN $feedbackUsersTable u ON u.id = f.user_id
      ORDER BY f.created_at ASC
    ''');
  }

  Future<int> count(String table) async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM $table');
    return result.first['c'] as int;
  }

  Future<void> _createV1Tables(Database db) async {
    await db.execute('''
      CREATE TABLE $deviceOwnerTable (
        uid TEXT PRIMARY KEY,
        email TEXT NOT NULL,
        display_name TEXT,
        photo_url TEXT,
        registered_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $feedbackUsersTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        contact TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    ConflictAlgorithm conflictAlgorithm = ConflictAlgorithm.abort,
  }) async {
    final db = await database;
    return db.insert(table, values, conflictAlgorithm: conflictAlgorithm);
  }

  Future<List<Map<String, Object?>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    final db = await database;
    return db.query(
      table,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
    );
  }

  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await database;
    return db.update(table, values, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await database;
    return db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
