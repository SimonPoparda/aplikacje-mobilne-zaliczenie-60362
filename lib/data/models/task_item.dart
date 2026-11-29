class TaskItem {
  const new({
    required this.title,
    required this.description,
    required this.updatedAt,
    this.id,
  });

  factory fromMap(Map<String, Object?> map) {
    return TaskItem(
      id: map['id'] as int?,
      title: map['title']! as String,
      description: map['description']! as String,
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }

  final int? id;
  final String title;
  final String description;
  final DateTime updatedAt;

  TaskItem copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? updatedAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
