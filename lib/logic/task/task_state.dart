import 'package:equatable/equatable.dart';
import '../../data/models/todo.dart';

class TaskState extends Equatable {
  final List<Todo> todos;
  final String query;
  final bool loading;
  final String? error;
  final bool online;

  const TaskState({
    this.todos = const [],
    this.query = '',
    this.loading = false,
    this.error,
    this.online = true,
  });

  List<Todo> get filtered {
    if (query.isEmpty) return todos;
    final q = query.toLowerCase();
    return todos.where((t) => t.title.toLowerCase().contains(q)).toList();
  }

  TaskState copyWith({
    List<Todo>? todos,
    String? query,
    bool? loading,
    String? error,
    bool? online,
  }) {
    return TaskState(
      todos: todos ?? this.todos,
      query: query ?? this.query,
      loading: loading ?? this.loading,
      error: error,
      online: online ?? this.online,
    );
  }

  @override
  List<Object?> get props => [todos, query, loading, error, online];
}
