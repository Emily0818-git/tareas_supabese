class Task {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final DateTime? dueAt;
  final bool isDone;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.dueAt,
    required this.isDone,
    required this.createdAt,
  });

  factory Task.fromMap(Map<String, dynamic> m) => Task(
    id: m['id'] as String,
    userId: m['user_id'] as String,
    title: m['title'] as String,
    description: m['description'] as String?,
    dueAt: m['due_at'] == null ? null : DateTime.parse(m['due_at'] as String),
    isDone: (m['is_done'] as bool?) ?? false,
    createdAt: DateTime.parse(m['created_at'] as String),
  );

  Map<String, dynamic> toInsert() => {
    'title': title,
    'description': description,
    'due_at': dueAt?.toIso8601String(),
    'is_done': isDone,
  };
}
