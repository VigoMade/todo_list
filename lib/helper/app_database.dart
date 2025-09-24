import 'dart:async';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:todo_list/model/todo.dart';


class AppDatabase {
  static final AppDatabase instance = AppDatabase._();
  AppDatabase._();

  static const _dbName = 'todos.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, _dbName);
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        is_done INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT
      )
    ''');
    await db.insert('todos', {
      'title': 'Lari Pagi',
      'description': 'Lari sembari kalcer abies',
      'is_done': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': null
    });
  }

  Future<int> insertTodo(Todo todo) async {
    final db = await database;
    return db.insert('todos', todo.toMap()..remove('id'));
  }

  Future<List<Todo>> getTodos({String? q, bool? onlyUndone}) async {
    final db = await database;
    String where = '';
    List<Object?> args = [];

    if (q != null && q.trim().isNotEmpty) {
      where += (where.isEmpty ? '' : ' AND ') + '(title LIKE ? OR description LIKE ?)';
      args.addAll(['%$q%', '%$q%']);
    }
    if (onlyUndone == true) {
      where += (where.isEmpty ? '' : ' AND ') + 'is_done = 0';
    }

    final maps = await db.query(
      'todos',
      where: where.isEmpty ? null : where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'is_done ASC, created_at DESC',
    );
    return maps.map((e) => Todo.fromMap(e)).toList();
  }

  Future<int> updateTodo(Todo todo) async {
    final db = await database;
    return db.update(
      'todos',
      todo.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  Future<int> deleteTodo(int id) async {
    final db = await database;
    return db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
