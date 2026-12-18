import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_assignment/app.dart';
import 'package:todo_assignment/controllers/todo_controller.dart';
import 'package:todo_assignment/data/todo_repository.dart';
import 'package:todo_assignment/models/todo_task.dart';

class MemoryTodoRepository implements TodoRepository {
  List<TodoTask> storedTasks = [];
  bool storedDarkMode = false;

  @override
  Future<List<TodoTask>> loadTasks() async => [...storedTasks];
  @override
  Future<void> saveTasks(List<TodoTask> tasks) async {
    storedTasks = [...tasks];
  }
  @override
  Future<bool> loadDarkMode() async => storedDarkMode;
  @override
  Future<void> saveDarkMode(bool isDarkMode) async {
    storedDarkMode = isDarkMode;
  }
}

void main() {
  testWidgets(
    'creates a task and navigates back to the list',
    (tester) async {
      final controller = TodoController(MemoryTodoRepository());
      await controller.load();
      await tester.pumpWidget(TodoApp(controller: controller));

      await tester.tap(find.text('New task'));
      await tester.pumpAndSettle();
      expect(find.text('New task'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Review notes');
      await tester.tap(find.text('Add task'));
      await tester.pumpAndSettle();

      expect(find.text('Review notes'), findsOneWidget);
      expect(find.text('To do'), findsOneWidget);
    },
  );

  testWidgets('switches between light and dark theme', (tester) async {
    final controller = TodoController(MemoryTodoRepository());
    await controller.load();
    await tester.pumpWidget(TodoApp(controller: controller));
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.light,
    );

    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );
  });

  testWidgets(
    'edits, completes, deletes, and restores a task',
    (tester) async {
      final controller = TodoController(MemoryTodoRepository());
      await controller.load();
      await tester.pumpWidget(TodoApp(controller: controller));

      await tester.tap(find.text('New task'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Read a chapter',
      );
      await tester.tap(find.text('Add task'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Read a chapter'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Read two chapters',
      );
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(find.text('Read two chapters'), findsOneWidget);

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      expect(find.text('Completed'), findsOneWidget);

      await tester.tap(find.byTooltip('Task actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Read two chapters'), findsOneWidget);
    },
  );
}
