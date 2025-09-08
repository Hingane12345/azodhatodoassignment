import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/todo.dart';
import '../../data/repositories/todo_repository.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TodoRepository repository;
  late final StreamSubscription _connSub;

  TaskBloc({required this.repository}) : super(const TaskState(loading: true)) {
    on<LoadTasks>(_onLoad);
    on<RefreshTasks>(_onRefresh);
    on<AddTask>(_onAdd);
    on<CompleteTask>(_onComplete);
    on<DeleteTask>(_onDelete);
    on<SearchQueryChanged>(_onSearch);
    on<ConnectivityChanged>(_onConnectivity);
    on<SyncPending>(_onSyncPending);

    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      final online = results != ConnectivityResult.none;
      add(ConnectivityChanged(online));
    });
  }

  Future<void> _onLoad(LoadTasks event, Emitter<TaskState> emit) async {
    emit(state.copyWith(loading: true, error: null));
    final list = await repository.loadTodos();
    emit(state.copyWith(loading: false, todos: list));
    add(RefreshTasks());
  }

  Future<void> _onRefresh(RefreshTasks event, Emitter<TaskState> emit) async {
    try {
      emit(state.copyWith(loading: true, error: null));
      await repository.syncPending();
      final list = await repository.loadTodos(refresh: true);
      emit(state.copyWith(loading: false, todos: list));
    } catch (e) {
      emit(state.copyWith(loading: false, error: 'Failed to refresh'));
    }
  }

  Future<void> _onAdd(AddTask event, Emitter<TaskState> emit) async {
    final created = await repository.addTodo(event.title);
    emit(state.copyWith(todos: [...state.todos, created]));
    add(SyncPending());
  }

  Future<void> _onComplete(CompleteTask event, Emitter<TaskState> emit) async {
    final updated = await repository.toggleComplete(event.todo);
    if (updated != null) {
      final next = state.todos.map((t) => t.id == updated.id ? updated : t).toList();
      emit(state.copyWith(todos: next));
      add(SyncPending());
    }
  }

  Future<void> _onDelete(DeleteTask event, Emitter<TaskState> emit) async {
    await repository.deleteTodo(event.todo);
    emit(state.copyWith(todos: state.todos.where((t) => t.id != event.todo.id).toList()));
    add(SyncPending());
  }

  void _onSearch(SearchQueryChanged event, Emitter<TaskState> emit) {
    emit(state.copyWith(query: event.query));
  }

  Future<void> _onConnectivity(ConnectivityChanged event, Emitter<TaskState> emit) async {
    emit(state.copyWith(online: event.online));
    if (event.online) {
      add(SyncPending());
    }
  }

  Future<void> _onSyncPending(SyncPending event, Emitter<TaskState> emit) async {
    await repository.syncPending();
    final list = await repository.loadTodos();
    emit(state.copyWith(todos: list));
  }

  @override
  Future<void> close() {
    _connSub.cancel();
    return super.close();
  }
}
