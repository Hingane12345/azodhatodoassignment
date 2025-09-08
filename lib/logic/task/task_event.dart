import '../../data/models/todo.dart';

abstract class TaskEvent {}
class LoadTasks extends TaskEvent {}
class RefreshTasks extends TaskEvent {}
class AddTask extends TaskEvent { final String title; AddTask(this.title); }
class CompleteTask extends TaskEvent { final Todo todo; CompleteTask(this.todo); }
class DeleteTask extends TaskEvent { final Todo todo; DeleteTask(this.todo); }
class SearchQueryChanged extends TaskEvent { final String query; SearchQueryChanged(this.query); }
class ConnectivityChanged extends TaskEvent { final bool online; ConnectivityChanged(this.online); }
class SyncPending extends TaskEvent {}
