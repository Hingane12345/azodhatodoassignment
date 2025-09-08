import 'package:dio/dio.dart';
import '../models/todo.dart';

class RemoteApi {
  final Dio dio;
  RemoteApi(this.dio);

  Future<List<Todo>> fetchTodos() async {
    final resp = await dio.get('/todos');
    final list = (resp.data as List).cast<Map>().take(50);
    return list.map((m) => Todo.fromJson(Map<String, dynamic>.from(m))).toList();
  }

  Future<String> createTodo(Todo todo) async {
    final resp = await dio.post('/todos', data: {
      'title': todo.title,
      'completed': todo.completed,
      'userId': todo.userId,
    });
    print("resp.toString()");
    print(resp.toString());
    return resp.data['id'].toString();
  }

  Future<void> patchTodo(String id, Map<String, dynamic> patch) async {
    await dio.patch('/todos/$id', data: patch);
  }

  Future<void> deleteTodo(String id) async {
    await dio.delete('/todos/$id');
  }
}
