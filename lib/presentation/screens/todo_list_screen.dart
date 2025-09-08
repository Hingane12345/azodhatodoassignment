import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/auth/auth_bloc.dart';
import '../../logic/auth/auth_event.dart';
import '../../logic/task/task_bloc.dart';
import '../../logic/task/task_event.dart';
import '../../logic/task/task_state.dart';
import '../widgets/todo_tile.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Azodha Todos'),
        actions: [
          IconButton(
            onPressed: () => context.read<AuthBloc>().add(AuthLoggedOut()),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search todos...'),
              onChanged: (q) => context.read<TaskBloc>().add(SearchQueryChanged(q)),
            ),
          ),
          Expanded(
            child: BlocConsumer<TaskBloc, TaskState>(
              listener: (context, state) {
                if (state.error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error!)));
                }
              },
              builder: (context, state) {
                if (state.loading && state.todos.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.filtered.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => context.read<TaskBloc>().add(RefreshTasks()),
                    child: ListView(
                      children: [
                        const SizedBox(height: 120),
                        const Icon(Icons.inbox, size: 64),
                        const SizedBox(height: 12),
                        Center(child: Text(state.query.isEmpty ? 'No todos yet' : 'No results for "${0}"'.replaceFirst("{0}", state.query))),
                        const SizedBox(height: 120),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => context.read<TaskBloc>().add(RefreshTasks()),
                  child: ListView.builder(
                    itemCount: state.filtered.length,
                    itemBuilder: (context, index) {
                      final t = state.filtered[index];
                      return TodoTile(todo: t);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final text = await _showAddDialog(context);
          if (text != null && text.trim().isNotEmpty) {
            context.read<TaskBloc>().add(AddTask(text.trim()));
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<String?> _showAddDialog(BuildContext context) async {
    _controller.clear();
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Task'),
          content: TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'e.g. Ship v1.2 to App Store'),
            onSubmitted: (v) => Navigator.of(context).pop(v),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.of(context).pop(_controller.text), child: const Text('Add')),
          ],
        );
      },
    );
  }
}
