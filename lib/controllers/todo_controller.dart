import 'package:flutter/foundation.dart';

import '../data/todo_repository.dart';
import '../models/todo_task.dart';

class TodoController extends ChangeNotifier {
  TodoController(this._repository);

  final TodoRepository _repository;
  List<TodoTask> _tasks = [];
  bool _isDarkMode = false;

  List<TodoTask> get tasks => List.unmodifiable(_tasks);
  bool get isDarkMode => _isDarkMode;
  int get pendingCount => _tasks.where((task) => !task.isCompleted).length;
  int get completedCount => _tasks.where((task) => task.isCompleted).length;

  Future<void> load() async {
    _tasks = await _repository.loadTasks();
    _isDarkMode = await _repository.loadDarkMode();
    _sortTasks();
    notifyListeners();
  }

  Future<void> addTask({required String title, String description = ''}) async {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'A task title is required.');
    }
    final now = DateTime.now();
    _tasks = [
      TodoTask(
        id: now.microsecondsSinceEpoch.toString(),
        title: normalizedTitle,
        description: description.trim(),
        createdAt: now,
      ),
      ..._tasks,
    ];
    notifyListeners();
    await _persistTasks();
  }

  Future<void> updateTask(
    String id, {
    required String title,
    String description = '',
  }) async {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'A task title is required.');
    }
    _tasks = _tasks
        .map((task) => task.id == id
            ? task.copyWith(
                title: normalizedTitle,
                description: description.trim(),
              )
            : task)
        .toList();
    notifyListeners();
    await _persistTasks();
  }

  Future<TodoTask?> deleteTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index < 0) return null;
    final deleted = _tasks[index];
    _tasks = [..._tasks]..removeAt(index);
    notifyListeners();
    await _persistTasks();
    return deleted;
  }

  Future<void> restoreTask(TodoTask task) async {
    if (_tasks.any((item) => item.id == task.id)) return;
    _tasks = [task, ..._tasks];
    _sortTasks();
    notifyListeners();
    await _persistTasks();
  }

  Future<void> toggleCompleted(String id) async {
    _tasks = _tasks
        .map((task) => task.id == id
            ? task.copyWith(isCompleted: !task.isCompleted)
            : task)
        .toList();
    notifyListeners();
    await _persistTasks();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    await _repository.saveDarkMode(_isDarkMode);
  }

  Future<void> _persistTasks() => _repository.saveTasks(_tasks);

  void _sortTasks() {
    _tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
