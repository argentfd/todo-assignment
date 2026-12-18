import 'package:flutter_test/flutter_test.dart';
import 'package:todo_assignment/controllers/todo_controller.dart';
import 'package:todo_assignment/data/todo_repository.dart';
import 'package:todo_assignment/models/todo.dart';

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
  late MemoryTodoRepository repository;
  late TodoController controller;

  setUp(() async {
    repository = MemoryTodoRepository();
    controller = TodoController(repository);
    await controller.load();
  });

  test('adds a trimmed todo and persists its note and due date', () async {
    final dueDate = DateTime(2026, 12, 31);
    await controller.addTodo(
      title: '  Plan the week  ',
      note: ' Notes ',
      dueDate: dueDate,
    );

    expect(controller.todos.single.title, 'Plan the week');
    expect(controller.todos.single.note, 'Notes');
    expect(controller.todos.single.dueDate, dueDate);
    expect(repository.storedTodos, controller.todos);
  });

  test('rejects an empty title', () async {
    await expectLater(
      controller.addTodo(title: '   '),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('edits, completes, and deletes a todo', () async {
    await controller.addTodo(title: 'Draft');
    final todo = controller.todos.single;
    await controller.updateTodo(todo.id, title: 'Draft report', note: 'First');
    await controller.toggleTodoDone(todo.id);

    expect(controller.completedCount, 1);
    expect(controller.findTodo(todo.id)?.title, 'Draft report');
    expect(controller.findTodo(todo.id)?.note, 'First');

    await controller.deleteTodo(todo.id);
    expect(controller.todos, isEmpty);
    expect(controller.findTodo(todo.id), isNull);
  });

  test('persists the selected theme', () async {
    await controller.toggleTheme();
    expect(controller.isDarkMode, isTrue);
    expect(repository.storedDarkMode, isTrue);
  });
}
