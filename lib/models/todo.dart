class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.dueDate,
    this.isDone = false,
  });

  final String id;
  final String title;
  final String note;
  final DateTime? dueDate;
  final bool isDone;

  Todo copyWith({
    String? title,
    String? note,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? isDone,
  }) =>
      Todo(
        id: id,
        title: title ?? this.title,
        note: note ?? this.note,
        dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
        isDone: isDone ?? this.isDone,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'dueDate': dueDate?.toIso8601String(),
        'isDone': isDone,
      };

  factory Todo.fromJson(Map<String, Object?> json) => Todo(
        id: json['id']! as String,
        title: json['title']! as String,
        note: json['note'] as String? ?? json['description'] as String? ?? '',
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.parse(json['dueDate']! as String),
        isDone: json['isDone'] as bool? ??
            json['isCompleted'] as bool? ??
            false,
      );
}
