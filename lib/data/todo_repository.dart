import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo.dart';

abstract interface class TodoRepository {
  Future<List<Todo>> loadTasks();
  Future<void> saveTasks(List<Todo> todos);
  Future<bool> loadDarkMode();
  Future<void> saveDarkMode(bool isDarkMode);
}

class SharedPreferencesTodoRepository implements TodoRepository {
  SharedPreferencesTodoRepository(this._preferences);

  static const _tasksKey = 'todo_tasks_v1';
  static const _darkModeKey = 'todo_dark_mode_v1';
  final SharedPreferences _preferences;

  @override
  Future<List<Todo>> loadTasks() async {
    final raw = _preferences.getString(_tasksKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Todo.fromJson(item as Map<String, Object?>))
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  @override
  Future<void> saveTasks(List<Todo> todos) async {
    await _preferences.setString(
      _tasksKey,
      jsonEncode(todos.map((todo) => todo.toJson()).toList()),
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
