import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/todo.dart';
import '../../logic/task/task_bloc.dart';
import '../../logic/task/task_event.dart';

class TodoTile extends StatelessWidget {
  final Todo todo;
  const TodoTile({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(todo.id),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 16),
        child: const Icon(Icons.delete),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete),
      ),
      onDismissed: (_) => context.read<TaskBloc>().add(DeleteTask(todo)),
      child: ListTile(
        leading: Checkbox(
          value: todo.completed,
          onChanged: (_) => context.read<TaskBloc>().add(CompleteTask(todo)),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.completed ? TextDecoration.lineThrough : null,
            fontStyle: todo.pending ? FontStyle.italic : FontStyle.normal,
          ),
        ),
        subtitle: todo.pending ? const Text('Syncing…') : null,
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () => context.read<TaskBloc>().add(DeleteTask(todo)),
        ),
      ),
    );
  }
}
