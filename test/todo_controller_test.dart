import 'package:flutter_test/flutter_test.dart';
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
  late MemoryTodoRepository repository;
  late TodoController controller;

  setUp(() async {
    repository = MemoryTodoRepository();
    controller = TodoController(repository);
    await controller.load();
  });

  test('adds a trimmed task and persists it', () async {
    await controller.addTask(
      title: '  Plan the week  ',
      description: ' Notes ',
    );
    expect(controller.tasks.single.title, 'Plan the week');
    expect(controller.tasks.single.description, 'Notes');
    expect(repository.storedTasks, controller.tasks);
  });

  test('rejects an empty title', () async {
    await expectLater(
      controller.addTask(title: '   '),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('edits, completes, deletes and restores a task', () async {
    await controller.addTask(title: 'Draft');
    final task = controller.tasks.single;
    await controller.updateTask(task.id, title: 'Draft report');
    await controller.toggleCompleted(task.id);
    expect(controller.completedCount, 1);
    final deleted = await controller.deleteTask(task.id);
    expect(controller.tasks, isEmpty);
    await controller.restoreTask(deleted!);
    expect(controller.tasks.single.title, 'Draft report');
    expect(controller.tasks.single.isCompleted, isTrue);
  });

  test('persists the selected theme', () async {
    await controller.toggleTheme();
    expect(controller.isDarkMode, isTrue);
    expect(repository.storedDarkMode, isTrue);
  });
}
