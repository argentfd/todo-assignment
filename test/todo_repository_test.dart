import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_assignment/data/todo_repository.dart';
import 'package:todo_assignment/models/todo_task.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late SharedPreferencesTodoRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    repository = SharedPreferencesTodoRepository(preferences);
  });

  test('round-trips tasks and theme preference', () async {
    final task = TodoTask(
      id: 'task-1',
      title: 'Submit assignment',
      description: 'Review the final version',
      isCompleted: true,
      createdAt: DateTime.utc(2026, 12, 18),
    );

    await repository.saveTasks([task]);
    await repository.saveDarkMode(true);

    final loadedTasks = await repository.loadTasks();
    expect(loadedTasks, hasLength(1));
    expect(loadedTasks.single.toJson(), task.toJson());
    expect(await repository.loadDarkMode(), isTrue);
  });
}
