import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_assignment/app.dart';
import 'package:todo_assignment/controllers/todo_controller.dart';
import 'package:todo_assignment/data/todo_repository.dart';
import 'package:todo_assignment/models/todo.dart';
import 'package:todo_assignment/screens/todo_list_screen.dart';

class MemoryTodoRepository implements TodoRepository {
  List<Todo> storedTodos = [];
  bool storedDarkMode = false;

  @override
  Future<List<Todo>> loadTasks() async => [...storedTodos];

  @override
  Future<void> saveTasks(List<Todo> todos) async {
    storedTodos = [...todos];
  }

  @override
  Future<bool> loadDarkMode() async => storedDarkMode;

  @override
  Future<void> saveDarkMode(bool isDarkMode) async {
    storedDarkMode = isDarkMode;
  }
}

void main() {
  testWidgets('creates a todo and displays its due date', (tester) async {
    final controller = TodoController(MemoryTodoRepository());
    await controller.load();
    await tester.pumpWidget(TodoApp(controller: controller));

    await tester.tap(find.text('Add your first todo'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save todo'))
          .onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextFormField).first, 'Review notes');
    await tester.tap(find.text('Choose due date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save todo'));
    await tester.pumpAndSettle();

    expect(find.text('Review notes'), findsOneWidget);
    expect(find.textContaining('Due '), findsOneWidget);
  });

  testWidgets('opens an existing todo, completes it, and deletes it', (
    tester,
  ) async {
    final repository = MemoryTodoRepository();
    final controller = TodoController(repository);
    await controller.load();
    await controller.addTodo(title: 'Read a chapter', note: 'Before class');
    await tester.pumpWidget(TodoApp(controller: controller));

    await tester.tap(find.text('Read a chapter'));
    await tester.pumpAndSettle();
    expect(find.text('Before class'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'Read two chapters',
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Read two chapters'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(controller.todos.single.isDone, isTrue);

    await tester.tap(find.byTooltip('Delete todo'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks yet!'), findsOneWidget);
  });

  testWidgets('shows an error for an unknown todo id', (tester) async {
    final controller = TodoController(MemoryTodoRepository());
    await controller.load();
    await tester.pumpWidget(TodoApp(controller: controller));

    final context = tester.element(find.byType(TodoListScreen));
    await Navigator.of(context).pushNamed<void>('/todo/missing-id');
    await tester.pumpAndSettle();

    expect(find.text('Todo not found'), findsOneWidget);
  });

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
}
