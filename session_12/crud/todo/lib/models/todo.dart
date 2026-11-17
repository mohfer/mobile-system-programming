class Todo {
  final int id;
  final String title;
  final bool completed;
  final String createdAt;

  const Todo({
    required this.id,
    required this.title,
    required this.completed,
    required this.createdAt,
  });

  factory Todo.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': int id,
        'title': String title,
        'completed': bool completed,
        'created_at': String createdAt,
      } =>
        Todo(id: id, title: title, completed: completed, createdAt: createdAt),
      _ => throw const FormatException('Failed to load todo.'),
    };
  }

  Todo copyWith({String? title, bool? completed}) {
    return Todo(
      id: id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      createdAt: createdAt,
    );
  }
}
