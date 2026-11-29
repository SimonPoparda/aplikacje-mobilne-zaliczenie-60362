import 'package:dsw60362/data/models/task_item.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  new _();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'dsw60362_tasks.db';
  static const int _databaseVersion = 2;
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
    final baseTime = DateTime.now();
    for (var i = 0; i < _initialSeedTasks.length; i++) {
      final entry = _initialSeedTasks[i];
      final timestamp = baseTime
          .subtract(Duration(minutes: i * 5))
          .toIso8601String();
      await db.insert(_tableName, <String, Object?>{
        'title': entry.$1,
        'description': entry.$2,
        'updated_at': timestamp,
      });
    }
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    final db = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await _seedTasks(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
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
    final db = await database;
    final id = await db.insert(
      _tableName,
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return id;
  }

  Future<List<TaskItem>> getTasks() async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      orderBy: 'updated_at DESC',
    );
    return maps.map(TaskItem.fromMap).toList();
  }

  Future<int> updateTask(TaskItem task) async {
    final db = await database;
    final count = await db.update(
      _tableName,
      task.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[task.id],
    );
    return count;
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    final count = await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    return count;
  }
}
