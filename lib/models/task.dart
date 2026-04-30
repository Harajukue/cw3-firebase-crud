class Task {
  final String id;
  final String title;
  final bool isComplete;
  final List<String> subtasks;
  final DateTime createdAt;

  const Task({
    required this.id,
    required this.title,
    this.isComplete = false,
    this.subtasks = const [],
    required this.createdAt,
  });

  Task copyWith({
    String? title,
    bool? isComplete,
    List<String>? subtasks,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      isComplete: isComplete ?? this.isComplete,
      subtasks: subtasks ?? this.subtasks,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'isComplete': isComplete,
        'subtasks': subtasks,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Task.fromMap(String id, Map<String, dynamic> map) => Task(
        id: id,
        title: map['title'] as String,
        isComplete: map['isComplete'] as bool? ?? false,
        subtasks: List<String>.from(map['subtasks'] as List? ?? []),
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
