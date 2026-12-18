import 'package:material_ui/material_ui.dart';

import '../controllers/todo_controller.dart';
import '../models/todo.dart';
import '../widgets/todo_item.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key, required this.controller});

  final TodoController controller;

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final _listKey = GlobalKey<AnimatedListState>();
  late List<Todo> _todos;

  TodoController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _todos = [...controller.todos];
    controller.addListener(_syncTodos);
  }

  @override
  void dispose() {
    controller.removeListener(_syncTodos);
    super.dispose();
  }

  void _syncTodos() {
    final latestTodos = controller.todos;
    setState(() {
      for (var index = _todos.length - 1; index >= 0; index--) {
        final todo = _todos[index];
        if (latestTodos.any((item) => item.id == todo.id)) continue;
        _todos.removeAt(index);
        _listKey.currentState?.removeItem(
          index,
          (context, animation) => _animatedItem(
            todo,
            animation,
            onToggle: () {},
            onOpen: () {},
            onDelete: () {},
          ),
        );
      }

      for (var index = 0; index < latestTodos.length; index++) {
        final todo = latestTodos[index];
        if (index < _todos.length && _todos[index].id == todo.id) {
          _todos[index] = todo;
        } else {
          _todos.insert(index, todo);
          _listKey.currentState?.insertItem(index);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Todos'),
        actions: [
          IconButton(
            tooltip: controller.isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: controller.toggleTheme,
            icon: Icon(
              controller.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            AnimatedList(
              key: _listKey,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              initialItemCount: _todos.length,
              itemBuilder: (context, index, animation) {
                final todo = _todos[index];
                return _animatedItem(
                  todo,
                  animation,
                  onToggle: () => controller.toggleTodoDone(todo.id),
                  onOpen: () => _openTodo(context, todo.id),
                  onDelete: () => _deleteTodo(context, todo),
                );
              },
            ),
            if (_todos.isEmpty) _EmptyState(onAdd: () => _openTodo(context)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add todo',
        onPressed: () => _openTodo(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _animatedItem(
    Todo todo,
    Animation<double> animation, {
    required VoidCallback onToggle,
    required VoidCallback onOpen,
    required VoidCallback onDelete,
  }) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TodoItem(
            key: ValueKey(todo.id),
            todo: todo,
            onToggle: onToggle,
            onOpen: onOpen,
            onDelete: onDelete,
          ),
        ),
      ),
    );
  }

  Future<void> _openTodo(BuildContext context, [String? id]) async {
    await Navigator.of(context)
        .pushNamed<void>(id == null ? '/todo/new' : '/todo/$id');
  }

  Future<void> _deleteTodo(BuildContext context, Todo todo) async {
    await controller.deleteTodo(todo.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('"${todo.title}" deleted')));
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.checklist_rounded, size: 58, color: colors.primary),
            const SizedBox(height: 18),
            Text(
              'No tasks yet!',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Add a todo to get started.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add your first todo'),
            ),
          ],
        ),
      ),
    );
  }
}
