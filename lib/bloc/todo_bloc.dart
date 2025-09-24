import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_list/repository/todo_repository.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoRepository repo;
  TodoBloc(this.repo) : super(const TodoState()) {
    on<TodoLoaded>(_onLoaded);
    on<TodoAdded>(_onAdded);
    on<TodoToggled>(_onToggled);
    on<TodoEdited>(_onEdited);
    on<TodoDeleted>(_onDeleted);
  }

  Future<void> _onLoaded(TodoLoaded e, Emitter<TodoState> emit) async {
    emit(state.copyWith(status: TodoStatus.loading));
    try {
      final data = await repo.all(q: e.q, onlyUndone: e.onlyUndone);
      emit(state.copyWith(status: TodoStatus.success, items: data, message: null));
    } catch (err) {
      emit(state.copyWith(status: TodoStatus.failure, message: err.toString()));
    }
  }

  Future<void> _onAdded(TodoAdded e, Emitter<TodoState> emit) async {
    try {
      await repo.add(e.todo);
      add(TodoLoaded());
    } catch (err) {
      emit(state.copyWith(status: TodoStatus.failure, message: err.toString()));
    }
  }

  Future<void> _onToggled(TodoToggled e, Emitter<TodoState> emit) async {
    try {
      await repo.update(e.todo.copyWith(isDone: !e.todo.isDone));
      add(TodoLoaded());
    } catch (err) {
      emit(state.copyWith(status: TodoStatus.failure, message: err.toString()));
    }
  }

  Future<void> _onEdited(TodoEdited e, Emitter<TodoState> emit) async {
    try {
      await repo.update(e.todo);
      add(TodoLoaded());
    } catch (err) {
      emit(state.copyWith(status: TodoStatus.failure, message: err.toString()));
    }
  }

  Future<void> _onDeleted(TodoDeleted e, Emitter<TodoState> emit) async {
    try {
      await repo.remove(e.id);
      add(TodoLoaded());
    } catch (err) {
      emit(state.copyWith(status: TodoStatus.failure, message: err.toString()));
    }
  }
}
