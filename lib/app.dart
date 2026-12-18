import 'package:flutter/material.dart';

import 'controllers/todo_controller.dart';
import 'models/todo_task.dart';
import 'screens/task_form_screen.dart';
import 'screens/todo_list_screen.dart';
import 'theme/app_theme.dart';

class TodoApp extends StatelessWidget {
  const TodoApp({super.key, required this.controller});

  final TodoController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => MaterialApp(
        title: 'Daymark Todo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        initialRoute: TodoListScreen.routeName,
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case TodoListScreen.routeName:
              return MaterialPageRoute<void>(
                builder: (_) => TodoListScreen(controller: controller),
                settings: settings,
              );
            case TaskFormScreen.routeName:
              final task = settings.arguments as TodoTask?;
              return MaterialPageRoute<void>(
                builder: (_) => TaskFormScreen(
                  controller: controller,
                  task: task,
                ),
                settings: settings,
              );
            default:
              return MaterialPageRoute<void>(
                builder: (_) => TodoListScreen(controller: controller),
              );
          }
        },
      ),
    );
  }
}
