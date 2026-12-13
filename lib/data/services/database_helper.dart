import 'package:dsw60362/core/constants/auth_constants.dart';
import 'package:dsw60362/data/models/task_item.dart';
import 'package:dsw60362/data/services/auth_preferences_service.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  new _();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'dsw60362_tasks.db';
  static const int _databaseVersion = 3;
  static const String _tableName = 'tasks';

  static const List<(String, String)> _initialSeedTasks = <(String, String)>[
    (
      'Prepare laboratory report',
      'Include project description, screenshots of all views, and conclusions.',
    ),
    (
      'Implement Sign In screen',
      'Match Figma colors, spacing, custom lock icon, and email validation.',
    ),
    (
      'Implement Sign Up screen',
      'Add registration fields, decorative header circles, and Back navigation.',
    ),
    (
      'Configure SharedPreferences session',
      'Save login state locally and redirect automatically to Home on launch.',
    ),
    (
      'Create SQLite database helper',
      'Store task title, description, and modification date in tasks table.',
    ),
    (
      'Test CRUD operations on Home',
      'Verify adding new tasks, editing existing rows, and deleting records.',
    ),
    (
      'Verify SingleChildScrollView list',
      'Ensure smooth vertical scrolling when tasks exceed screen height.',
    ),
    (
      'Export project archive and push Git',
      'Clean build artifacts, export lightweight zip, and push commits to GitHub.',
    ),
  ];

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<void> _seedTasks(Database db) async {
    final defaultEmail = AuthPreferencesService.normalizeEmail(
      AuthConstants.defaultEmail,
    );
    final baseTime = DateTime.now();
    for (var i = 0; i < _initialSeedTasks.length; i++) {
      final entry = _initialSeedTasks[i];
      final timestamp = baseTime
          .subtract(Duration(minutes: i * 5))
          .toIso8601String();
      await db.insert(_tableName, <String, Object?>{
        'user_email': defaultEmail,
        'title': entry.$1,
        'description': entry.$2,
        'updated_at': timestamp,
      });
    }
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);
    final defaultEmail = AuthPreferencesService.normalizeEmail(
      AuthConstants.defaultEmail,
    );

    final db = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_email TEXT NOT NULL,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE INDEX idx_tasks_user_email ON $_tableName (user_email)
        ''');
        await _seedTasks(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await db.execute('''
            ALTER TABLE $_tableName
            ADD COLUMN user_email TEXT NOT NULL DEFAULT '$defaultEmail'
          ''');
          await db.execute('''
            CREATE INDEX IF NOT EXISTS idx_tasks_user_email
            ON $_tableName (user_email)
          ''');
        }
        if (oldVersion < 2) {
          final existing = await db.query(_tableName);
          if (existing.length <= 2) {
            await db.delete(_tableName);
            await _seedTasks(db);
          }
        }
      },
    );
    return db;
  }

  Future<int> insertTask(TaskItem task) async {
    final normalizedEmail = AuthPreferencesService.normalizeEmail(
      task.userEmail,
    );
    final db = await database;
    final id = await db.insert(
      _tableName,
      task.copyWith(userEmail: normalizedEmail).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return id;
  }

  Future<List<TaskItem>> getTasks({required String userEmail}) async {
    final normalizedEmail = AuthPreferencesService.normalizeEmail(userEmail);
    final db = await database;
    final maps = await db.query(
      _tableName,
      where: 'user_email = ?',
      whereArgs: <Object?>[normalizedEmail],
      orderBy: 'updated_at DESC',
    );
    return maps.map(TaskItem.fromMap).toList();
  }

  Future<int> updateTask(TaskItem task) async {
    final normalizedEmail = AuthPreferencesService.normalizeEmail(
      task.userEmail,
    );
    final db = await database;
    final count = await db.update(
      _tableName,
      task.copyWith(userEmail: normalizedEmail).toMap(),
      where: 'id = ? AND user_email = ?',
      whereArgs: <Object?>[task.id, normalizedEmail],
    );
    return count;
  }

  Future<int> deleteTask({
    required int id,
    required String userEmail,
  }) async {
    final normalizedEmail = AuthPreferencesService.normalizeEmail(userEmail);
    final db = await database;
    final count = await db.delete(
      _tableName,
      where: 'id = ? AND user_email = ?',
      whereArgs: <Object?>[id, normalizedEmail],
    );
    return count;
  }
}
