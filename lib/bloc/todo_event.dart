import 'package:equatable/equatable.dart';
import 'package:todo_list/model/todo.dart';


abstract class TodoEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class TodoLoaded extends TodoEvent {
  final String? q;
  final bool? onlyUndone;
  TodoLoaded({this.q, this.onlyUndone});
}

class TodoAdded extends TodoEvent {
  final Todo todo;
  TodoAdded(this.todo);
  @override
  List<Object?> get props => [todo];
}

class TodoToggled extends TodoEvent {
  final Todo todo;
  TodoToggled(this.todo);
  @override
  List<Object?> get props => [todo];
}

class TodoEdited extends TodoEvent {
  final Todo todo;
  TodoEdited(this.todo);
  @override
  List<Object?> get props => [todo];
}

class TodoDeleted extends TodoEvent {
  final int id;
  TodoDeleted(this.id);
  @override
  List<Object?> get props => [id];
}
