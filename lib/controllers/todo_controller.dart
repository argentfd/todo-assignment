import 'package:flutter/foundation.dart';

import '../data/todo_repository.dart';
import '../models/todo.dart';

class TodoController extends ChangeNotifier {
  TodoController(this._repository);

  final TodoRepository _repository;
  List<Todo> _todos = [];
  bool _isDarkMode = false;

  List<Todo> get todos => List.unmodifiable(_todos);
  bool get isDarkMode => _isDarkMode;
  int get pendingCount => _todos.where((todo) => !todo.isDone).length;
  int get completedCount => _todos.where((todo) => todo.isDone).length;

  Todo? findTodo(String id) {
    for (final todo in _todos) {
      if (todo.id == id) return todo;
    }
    return null;
  }

  Future<void> load() async {
    _todos = await _repository.loadTasks();
    _isDarkMode = await _repository.loadDarkMode();
    _sortTodos();
    notifyListeners();
  }

  Future<void> addTodo({
    required String title,
    String note = '',
    DateTime? dueDate,
  }) async {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'A todo title is required.');
    }
    _todos = [
      Todo(
        id: _createId(),
        title: normalizedTitle,
        note: note.trim(),
        dueDate: dueDate,
      ),
      ..._todos,
    ];
    notifyListeners();
    await _persistTodos();
  }

  Future<void> updateTodo(
    String id, {
    required String title,
    String note = '',
    DateTime? dueDate,
  }) async {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'A todo title is required.');
    }
    _todos = _todos
        .map(
          (todo) => todo.id == id
              ? todo.copyWith(
                  title: normalizedTitle,
                  note: note.trim(),
                  dueDate: dueDate,
                  clearDueDate: dueDate == null,
                )
              : todo,
        )
        .toList();
    notifyListeners();
    await _persistTodos();
  }

  Future<void> deleteTodo(String id) async {
    _todos = _todos.where((todo) => todo.id != id).toList();
    notifyListeners();
    await _persistTodos();
  }

  Future<void> toggleTodoDone(String id) async {
    _todos = _todos
        .map(
          (todo) => todo.id == id ? todo.copyWith(isDone: !todo.isDone) : todo,
        )
        .toList();
    notifyListeners();
    await _persistTodos();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    await _repository.saveDarkMode(_isDarkMode);
  }

  Future<void> _persistTodos() => _repository.saveTasks(_todos);

  String _createId() {
    final baseId = DateTime.now().microsecondsSinceEpoch.toString();
    var id = baseId;
    var suffix = 1;
    while (findTodo(id) != null) {
      id = '$baseId-$suffix';
      suffix++;
    }
    return id;
  }

  void _sortTodos() {
    _todos.sort((a, b) {
      final aDate = a.dueDate;
      final bDate = b.dueDate;
      if (aDate != null && bDate != null) return aDate.compareTo(bDate);
      if (aDate != null) return -1;
      if (bDate != null) return 1;
      return a.title.compareTo(b.title);
    });
  }
}
