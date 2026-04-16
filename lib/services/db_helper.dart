import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_model.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  Future<Database> initDb() async {
    String path = join(await getDatabasesPath(), 'strm_tasks.db');
    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute(
        "CREATE TABLE tasks(id TEXT PRIMARY KEY, title TEXT, description TEXT, isSynced INTEGER)"
      );
    });
  }

  // Insert a new task (Offline Mode)
  Future<void> insertTask(Task task) async {
    final dbClient = await db;
    await dbClient.insert('tasks', task.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Get all tasks for the UI
  Future<List<Task>> getAllTasks() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query('tasks');
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  // Get only unsynced tasks for the Sync Service
  Future<List<Task>> getUnsyncedTasks() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query('tasks', where: 'isSynced = ?', whereArgs: [0]);
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }
}