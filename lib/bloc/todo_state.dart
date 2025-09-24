import 'package:equatable/equatable.dart';
import 'package:todo_list/model/todo.dart';


enum TodoStatus { initial, loading, success, failure }

class TodoState extends Equatable {
  final TodoStatus status;
  final List<Todo> items;
  final String? message;

  const TodoState({
    this.status = TodoStatus.initial,
    this.items = const [],
    this.message,
  });

  TodoState copyWith({
    TodoStatus? status,
    List<Todo>? items,
    String? message,
  }) {
    return TodoState(
      status: status ?? this.status,
      items: items ?? this.items,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, items, message];
}
