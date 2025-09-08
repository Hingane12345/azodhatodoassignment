import 'package:hive/hive.dart';
import '../data/models/todo.dart';

const todosBoxName = 'todos_sync';
const opsBoxName = 'ops_sync';

Future<void> initHiveBoxes() async {
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(TodoAdapter());
  }
  await Hive.openBox<Todo>(todosBoxName);
  await Hive.openBox<Map>(opsBoxName);
}

Box<Todo> todosBox() => Hive.box<Todo>(todosBoxName);
Box<Map> opsBox() => Hive.box<Map>(opsBoxName);
