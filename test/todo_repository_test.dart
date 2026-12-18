import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_assignment/data/todo_repository.dart';
import 'package:todo_assignment/models/todo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late SharedPreferencesTodoRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    repository = SharedPreferencesTodoRepository(preferences);
  });

  test('round-trips todos and theme preference', () async {
    final todo = Todo(
      id: 'todo-1',
      title: 'Submit assignment',
      note: 'Review the final version',
      dueDate: DateTime(2026, 12, 31),
      isDone: true,
    );

    await repository.saveTasks([todo]);
    await repository.saveDarkMode(true);

    final loadedTodos = await repository.loadTasks();
    expect(loadedTodos, hasLength(1));
    expect(loadedTodos.single.toJson(), todo.toJson());
    expect(await repository.loadDarkMode(), isTrue);
  });

  test('loads saved todos from the previous task format', () async {
    await preferences.setString(
      'todo_tasks_v1',
      '[{"id":"old-1","title":"Old task","description":"An old note",'
          '"isCompleted":true,"createdAt":"2026-12-18T00:00:00.000"}]',
    );

    final loadedTodos = await repository.loadTasks();
    expect(loadedTodos.single.note, 'An old note');
    expect(loadedTodos.single.isDone, isTrue);
  });
}
