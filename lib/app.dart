import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/dio_client.dart';
import 'data/repositories/todo_repository.dart';
import 'logic/auth/auth_bloc.dart';
import 'logic/auth/auth_event.dart';
import 'logic/auth/auth_state.dart';
import 'logic/task/task_bloc.dart';
import 'logic/task/task_event.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/todo_list_screen.dart';

class AzodhaApp extends StatelessWidget {
  const AzodhaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dio = DioClient().dio;
    final repo = TodoRepository(dio: dio);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()..add(AuthStarted())),
        BlocProvider(create: (_) => TaskBloc(repository: repo)..add(LoadTasks())),
      ],
      child: MaterialApp(
        title: 'Azodha Todo',
        theme: ThemeData(useMaterial3: true),
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is Authenticated) return const TodoListScreen();
            if (state is Unauthenticated) return const LoginScreen();
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          },
        ),
      ),
    );
  }
}
