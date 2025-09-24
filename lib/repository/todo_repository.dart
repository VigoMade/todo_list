

import 'package:todo_list/helper/app_database.dart';
import 'package:todo_list/model/todo.dart';

abstract class ITodoRepository {
  Future<List<Todo>> all({String? q, bool? onlyUndone});
  Future<Todo?> getById(int id);
  Future<int> add(Todo t);
  Future<int> update(Todo t);
  Future<int> upsert(Todo t); 
  Future<int> remove(int id);
  Future<int> toggleDone(Todo t);
}

class RepoException implements Exception {
  final String message;
  RepoException(this.message);
  @override
  String toString() => 'RepoException: $message';
}

class TodoRepository implements ITodoRepository {
  final AppDatabase _db;
  TodoRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  @override
  Future<List<Todo>> all({String? q, bool? onlyUndone}) async {
    try {
      return _db.getTodos(q: q, onlyUndone: onlyUndone);
    } catch (e) {
      throw RepoException('Gagal memuat todos: $e');
    }
  }

  @override
  Future<Todo?> getById(int id) async {
    try {
      final db = await _db.database;
      final maps = await db.query('todos', where: 'id = ?', whereArgs: [id], limit: 1);
      if (maps.isEmpty) return null;
      return Todo.fromMap(maps.first);
    } catch (e) {
      throw RepoException('Gagal mengambil todo #$id: $e');
    }
  }

  @override
  Future<int> add(Todo t) async {
    try {
      return _db.insertTodo(t);
    } catch (e) {
      throw RepoException('Gagal menambah todo: $e');
    }
  }

  @override
  Future<int> update(Todo t) async {
    if (t.id == null) throw RepoException('Update butuh id');
    try {
      return _db.updateTodo(t);
    } catch (e) {
      throw RepoException('Gagal mengupdate todo #${t.id}: $e');
    }
  }

  @override
  Future<int> upsert(Todo t) async {
    try {
      if (t.id == null) {
        return await add(t);
      } else {
        return await update(t);
      }
    } catch (e) {
      throw RepoException('Gagal upsert todo: $e');
    }
  }

  @override
  Future<int> remove(int id) async {
    try {
      return _db.deleteTodo(id);
    } catch (e) {
      throw RepoException('Gagal menghapus todo #$id: $e');
    }
  }

  @override
  Future<int> toggleDone(Todo t) async {
    try {
      final updated = t.copyWith(isDone: !t.isDone);
      return update(updated);
    } catch (e) {
      throw RepoException('Gagal toggle todo #${t.id}: $e');
    }
  }
}
