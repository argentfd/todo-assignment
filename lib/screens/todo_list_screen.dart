import 'package:flutter/material.dart';

import '../controllers/todo_controller.dart';
import '../models/todo_task.dart';
import '../widgets/task_tile.dart';
import 'task_form_screen.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key, required this.controller});

  static const routeName = '/';
  final TodoController controller;

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final Set<String> _removingTaskIds = {};

  TodoController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.check_circle_outline_rounded),
            SizedBox(width: 10),
            Text('Daymark'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: controller.isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: controller.toggleTheme,
            icon: Icon(controller.isDarkMode
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = constraints.maxWidth > 600 ? 48.0 : 20.0;
            return CustomScrollView(
              key: const PageStorageKey('todo-list'),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontal, 22, horizontal, 18),
                  sliver: SliverToBoxAdapter(
                    child: _Header(controller: controller),
                  ),
                ),
                if (controller.tasks.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(onAdd: () => _openForm(context)),
                  )
                else ...[
                  _section(
                    context,
                    title: 'To do',
                    count: controller.pendingCount,
                    tasks: controller.tasks
                        .where((task) => !task.isCompleted)
                        .toList(),
                    horizontal: horizontal,
                  ),
                  if (controller.completedCount > 0)
                    _section(
                      context,
                      title: 'Completed',
                      count: controller.completedCount,
                      tasks: controller.tasks
                          .where((task) => task.isCompleted)
                          .toList(),
                      horizontal: horizontal,
                    ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: MediaQuery.paddingOf(context).bottom + 96,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New task'),
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    required int count,
    required List<TodoTask> tasks,
    required double horizontal,
  }) {
    if (tasks.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 0),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(width: 9),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('$count'),
                  ),
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return Padding(
                key: ValueKey(task.id),
                padding: const EdgeInsets.only(bottom: 10),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  reverseDuration: const Duration(milliseconds: 160),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => SizeTransition(
                    sizeFactor: animation,
                    axisAlignment: -1,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: _removingTaskIds.contains(task.id)
                      ? SizedBox.shrink(key: ValueKey('removing-${task.id}'))
                      : TaskTile(
                          key: ValueKey('task-${task.id}'),
                          task: task,
                          onToggle: () => controller.toggleCompleted(task.id),
                          onEdit: () => _openForm(context, task),
                          onDelete: () => _delete(context, task),
                        ),
                  ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(BuildContext context, [TodoTask? task]) async {
    await Navigator.of(context).pushNamed<void>(
      TaskFormScreen.routeName,
      arguments: task,
    );
  }

  Future<void> _delete(BuildContext context, TodoTask task) async {
    if (_removingTaskIds.contains(task.id)) return;
    setState(() => _removingTaskIds.add(task.id));
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    final deleted = await controller.deleteTask(task.id);
    if (mounted) setState(() => _removingTaskIds.remove(task.id));
    if (deleted == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('“${task.title}” deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => controller.restoreTask(deleted),
          ),
        ),
      );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller});
  final TodoController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = controller.pendingCount + controller.completedCount;
    final progress = total == 0 ? 0.0 : controller.completedCount / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('A little more focused.', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          total == 0
              ? 'Make room for what matters today.'
              : '${controller.pendingCount} '
                  '${controller.pendingCount == 1 ? 'task' : 'tasks'} left · '
                  '${controller.completedCount} done',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (total > 0) ...[
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ],
    );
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
            Icon(Icons.spa_outlined, size: 54, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              'Your list is clear',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Add a task when something comes to mind.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add your first task'),
            ),
          ],
        ),
      ),
    );
  }
}
