import '../../core/hive_boxes.dart';
import '../models/todo.dart';

class LocalCache {
  final _todos = todosBox();
  final _ops = opsBox();

  List<Todo> getAll() {
    return _todos.values.toList().cast<Todo>()..sort((a,b)=>a.id.compareTo(b.id));
  }

  void put(Todo todo) {
    _todos.put(todo.id.toString(), todo);
  }

  void putAll(List<Todo> todos) {
    for (final t in todos) {
      _todos.put(t.id.toString(), t);
    }
  }

  void delete(String id) {
    _todos.delete(id.toString());
  }

  List<Map> getPendingOps() => _ops.values.cast<Map>().toList();

  void enqueueOp(Map op) => _ops.add(op);

  void replaceOps(List<Map> ops) {
    _ops.clear();
    for (final op in ops) _ops.add(op);
  }

  void clearOps() => _ops.clear();
}
