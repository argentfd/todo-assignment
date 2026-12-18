import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo_task.dart';

abstract interface class TodoRepository {
  Future<List<TodoTask>> loadTasks();
  Future<void> saveTasks(List<TodoTask> tasks);
  Future<bool> loadDarkMode();
  Future<void> saveDarkMode(bool isDarkMode);
}

class SharedPreferencesTodoRepository implements TodoRepository {
  SharedPreferencesTodoRepository(this._preferences);

  static const _tasksKey = 'todo_tasks_v1';
  static const _darkModeKey = 'todo_dark_mode_v1';
  final SharedPreferences _preferences;

  @override
  Future<List<TodoTask>> loadTasks() async {
    final raw = _preferences.getString(_tasksKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => TodoTask.fromJson(item as Map<String, Object?>))
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  @override
  Future<void> saveTasks(List<TodoTask> tasks) async {
    await _preferences.setString(
      _tasksKey,
      jsonEncode(tasks.map((task) => task.toJson()).toList()),
    );
  }

  @override
  Future<bool> loadDarkMode() async =>
      _preferences.getBool(_darkModeKey) ?? false;

  @override
  Future<void> saveDarkMode(bool isDarkMode) async {
    await _preferences.setBool(_darkModeKey, isDarkMode);
  }
}
