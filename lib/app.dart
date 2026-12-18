import 'package:flutter/material.dart';

import 'controllers/todo_controller.dart';
import 'screens/todo_detail_screen.dart';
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
        onGenerateRoute: (settings) {
          final route = Uri.tryParse(settings.name ?? '/');
          final segments = route?.pathSegments ?? const <String>[];

          if (settings.name == '/' || segments.isEmpty) {
            return MaterialPageRoute<void>(
              builder: (_) => TodoListScreen(controller: controller),
              settings: settings,
            );
          }

          if (segments.length == 2 && segments.first == 'todo') {
            final id = segments[1] == 'new' ? null : segments[1];
            return MaterialPageRoute<void>(
              builder: (_) => TodoDetailScreen(
                controller: controller,
                todoId: id,
              ),
              settings: settings,
            );
          }

          return MaterialPageRoute<void>(
            builder: (_) => TodoListScreen(controller: controller),
            settings: settings,
          );
        },
      ),
    );
  }
}
