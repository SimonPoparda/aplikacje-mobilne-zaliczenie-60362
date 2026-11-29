import 'package:dsw60362/data/models/task_item.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  new _();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'dsw60362_tasks.db';
  static const int _databaseVersion = 1;
  static const String _tableName = 'tasks';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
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

        final now = DateTime.now().toIso8601String();
        await db.insert(_tableName, <String, Object?>{
          'title': 'Prepare laboratory report',
          'description': 'Include screenshots of Sign In, Sign Up and Home screens.',
          'updated_at': now,
        });
        await db.insert(_tableName, <String, Object?>{
          'title': 'Test SQLite CRUD operations',
          'description': 'Verify creating, updating and deleting tasks on emulator.',
          'updated_at': now,
        });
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
