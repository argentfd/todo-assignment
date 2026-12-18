import 'package:flutter/material.dart';

import '../controllers/todo_controller.dart';
import '../models/todo_task.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    super.key,
    required this.controller,
    this.task,
  });

  static const routeName = '/task';
  final TodoController controller;
  final TodoTask? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.task?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Go back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(_isEditing ? 'Edit task' : 'New task'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = constraints.maxWidth > 600 ? 48.0 : 20.0;
            return Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 28),
                children: [
                  Text(
                    _isEditing ? 'Make it clearer.' : 'Capture the thought.',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Keep it simple. You can always change it later.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'TITLE',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    autofocus: true,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'What needs to get done?',
                      prefixIcon: Icon(Icons.check_circle_outline_rounded),
                      counterText: '',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a task title.';
                      }
                      if (value.trim().length > 80) {
                        return 'Keep the title to 80 characters or fewer.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Text('DESCRIPTION  ·  OPTIONAL',
                      style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionController,
                    maxLength: 500,
                    minLines: 4,
                    maxLines: 7,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Add a note or a few helpful details…',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: Icon(
                      _isEditing ? Icons.check_rounded : Icons.add_rounded,
                    ),
                    label: Text(_isEditing ? 'Save changes' : 'Add task'),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text;
    final description = _descriptionController.text;
    if (_isEditing) {
      await widget.controller.updateTask(
        widget.task!.id,
        title: title,
        description: description,
      );
    } else {
      await widget.controller.addTask(title: title, description: description);
    }
    if (mounted) Navigator.of(context).pop();
  }
}
