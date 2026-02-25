class TaskReminder {
  final String? id;
  final String title;
  final String? notes;
  final DateTime dueDate;
  final bool isCompleted;
  final String? sourceId; // e.g., BreedingPair ID or FryBatch ID
  final DateTime createdAt;

  TaskReminder({
    this.id,
    required this.title,
    this.notes,
    required this.dueDate,
    this.isCompleted = false,
    this.sourceId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'due_date': dueDate.toIso8601String(),
      'is_completed': isCompleted ? 1 : 0,
      'source_id': sourceId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TaskReminder.fromMap(Map<String, dynamic> map) {
    return TaskReminder(
      id: map['id'],
      title: map['title'],
      notes: map['notes'],
      dueDate: DateTime.parse(map['due_date']),
      isCompleted: map['is_completed'] == 1,
      sourceId: map['source_id'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  TaskReminder copyWith({
    String? id,
    String? title,
    String? notes,
    DateTime? dueDate,
    bool? isCompleted,
    String? sourceId,
    DateTime? createdAt,
  }) {
    return TaskReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      sourceId: sourceId ?? this.sourceId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
