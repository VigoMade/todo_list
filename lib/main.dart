import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_list/helper/app_database.dart';
import 'package:todo_list/repository/todo_repository.dart';
import 'package:todo_list/screen/add_edit_todo_screen.dart';
import 'package:todo_list/screen/main_todo_screen.dart';
import 'bloc/todo_bloc.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final db = AppDatabase.instance;
  final repo = TodoRepository(db: db);

  runApp(MyApp(repo: repo));
}

class MyApp extends StatelessWidget {
  final TodoRepository repo;
  const MyApp({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TodoBloc(repo),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Todo List',
        theme: ThemeData(useMaterial3: true),

        initialRoute: '/',
        routes: {
          '/': (_) => const MainTodoScreen(),
          '/edit': (_) => const AddEditScreen(),
        },
      ),
    );
  }
}
