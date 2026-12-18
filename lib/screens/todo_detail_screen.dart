import 'package:flutter/material.dart';

import '../controllers/todo_controller.dart';
import '../models/todo.dart';

class TodoDetailScreen extends StatefulWidget {
  const TodoDetailScreen({
    super.key,
    required this.controller,
    this.todoId,
  });

  final TodoController controller;
  final String? todoId;

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  DateTime? _dueDate;

  Todo? get _todo =>
      widget.todoId == null ? null : widget.controller.findTodo(widget.todoId!);

  bool get _isEditing => widget.todoId != null;
  bool get _canSave => _titleController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    final todo = _todo;
    _titleController = TextEditingController(text: todo?.title ?? '');
    _noteController = TextEditingController(text: todo?.note ?? '');
    _dueDate = todo?.dueDate;
    _titleController.addListener(_onTitleChanged);
  }

  @override
  void dispose() {
    _titleController
      ..removeListener(_onTitleChanged)
      ..dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onTitleChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final todo = _todo;
    if (_isEditing && todo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Todo')),
        body: const Center(child: Text('Todo not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit todo' : 'New todo'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete todo',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                _isEditing ? 'Update your todo' : 'What needs to get done?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _titleController,
                autofocus: !_isEditing,
                maxLength: 100,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'Enter a todo title',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter a title.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Add more details',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _selectDueDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        _dueDate == null
                            ? 'Choose due date'
                            : _formatDate(_dueDate!),
                      ),
                    ),
                  ),
                  if (_dueDate != null)
                    IconButton(
                      tooltip: 'Clear due date',
                      onPressed: () => setState(() => _dueDate = null),
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _canSave ? _save : null,
                child: Text(_isEditing ? 'Save changes' : 'Save todo'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDueDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selectedDate != null) {
      setState(() => _dueDate = selectedDate);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text;
    final note = _noteController.text;
    final todo = _todo;
    if (todo == null) {
      await widget.controller.addTodo(
        title: title,
        note: note,
        dueDate: _dueDate,
      );
    } else {
      await widget.controller.updateTodo(
        todo.id,
        title: title,
        note: note,
        dueDate: _dueDate,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final todo = _todo;
    if (todo == null) return;
    await widget.controller.deleteTodo(todo.id);
    if (mounted) Navigator.of(context).pop();
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
