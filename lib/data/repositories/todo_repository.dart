import 'dart:math';
import '../datasources/local_cache.dart';
import '../datasources/remote_api.dart';
import '../models/todo.dart';
import 'package:dio/dio.dart';

class TodoRepository {
  final RemoteApi remote;
  final LocalCache local;

  TodoRepository({required Dio dio}) : remote = RemoteApi(dio), local = LocalCache();

  Future<List<Todo>> loadTodos({bool refresh = false}) async {
    final localList = local.getAll();
    if (!refresh) return localList;
    try {
      final remoteList = await remote.fetchTodos();
      print("remoteList.length");
      print(remoteList.toString());
      print(remoteList.length);
      final pendingIds = localList.where((t) => t.pending).map((t) => t.id).toSet();
      for (final t in localList) {
        if (!pendingIds.contains(t.id)) {
          local.delete(t.id);
        }
      }
      local.putAll(remoteList);
      return local.getAll();
    } catch (_) {
      return localList;
    }
  }

  Future<Todo> addTodo(String title) async {
    final tempId = 'local-\${DateTime.now().millisecondsSinceEpoch}-\${Random().nextInt(9999)}';
    final todo = Todo(id: tempId, userId: 1, title: title, completed: false, pending: true);

    // optimistic insert
    local.put(todo);
    local.enqueueOp({'type': 'create', 'localId': tempId, 'payload': todo.toJson()});

    try {
      final newId = await remote.createTodo(todo);
      // Replace local temp with server-backed todo
      local.delete(tempId);
      final created = todo.copyWith(id: newId, pending: false);
      local.put(created);
      return created;
    } catch (_) {
      // remain pending
      return todo;
    }
  }

  Future<Todo?> toggleComplete(Todo t) async {
    final updated = t.copyWith(completed: !t.completed, pending: true);
    local.put(updated);
    local.enqueueOp({'type': 'patch', 'id': t.id, 'payload': {'completed': updated.completed}});

    // If t.id is a server id, try immediate patch
    if (!t.id.startsWith('local-')) {
      try {
        await remote.patchTodo(t.id, {'completed': updated.completed});
        final synced = updated.copyWith(pending: false);
        local.put(synced);
        return synced;
      } catch (_) {
        return updated;
      }
    } else {
      // Can't patch a local-only id yet, will sync later
      return updated;
    }
  }

  Future<void> deleteTodo(Todo t) async {
    // remove locally
    local.delete(t.id);
    local.enqueueOp({'type': 'delete', 'id': t.id});
    if (!t.id.startsWith('local-')) {
      try {
        await remote.deleteTodo(t.id);
      } catch (_) {
        // will retry later
      }
    }
  }

  Future<void> syncPending() async {
    final ops = local.getPendingOps().map((e) => Map<String, dynamic>.from(e)).toList();
    if (ops.isEmpty) return;
    final remaining = <Map<String, dynamic>>[];

    // Process in-order and update subsequent ops when a create returns a new id
    for (var i = 0; i < ops.length; i++) {
      final op = Map<String, dynamic>.from(ops[i]);
      final type = op['type'] as String? ?? '';
      try {
        if (type == 'create') {
          final localId = op['localId'] as String;
          final payload = Map<String, dynamic>.from(op['payload']);
          final todo = Todo.fromJson(payload);

          // send create
          final newId = await remote.createTodo(todo);

          // replace local
          local.delete(localId);
          final saved = todo.copyWith(id: newId, pending: false);
          local.put(saved);

          // Update any later ops in memory that referenced localId -> replace with newId
          for (var j = i + 1; j < ops.length; j++) {
            final other = ops[j] as Map;
            if (other.containsKey('id') && other['id'] == localId) {
              other['id'] = newId;
            }
            if (other.containsKey('localId') && other['localId'] == localId) {
              other['localId'] = newId;
            }
            if (other.containsKey('payload')) {
              // payloads typically don't carry the id, so usually nothing to do
            }
          }
        } else if (type == 'patch') {
          var id = op['id'] as String;
          final payload = Map<String, dynamic>.from(op['payload']);
          if (id.startsWith('local-')) {
            // can't patch yet, postpone
            remaining.add(op);
            continue;
          }
          await remote.patchTodo(id, payload);
          final existing = local.getAll().firstWhere((t) => t.id == id, orElse: () => null as Todo);
          if (existing != null) local.put(existing.copyWith(pending: false));
        } else if (type == 'delete') {
          var id = op['id'] as String;
          if (id.startsWith('local-')) {
            // local-only item already removed locally; nothing to do remotely
            continue;
          }
          await remote.deleteTodo(id);
        } else {
          // unknown op -> skip
        }
      } catch (e) {
        // on failure, keep op for retry later
        remaining.add(op);
      }
    }

    // Replace ops with remaining (failed) ones
    local.replaceOps(remaining);
  }
}
