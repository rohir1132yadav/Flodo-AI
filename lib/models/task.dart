enum TaskStatus {
  todo('To-Do'),
  inProgress('In Progress'),
  done('Done');

  const TaskStatus(this.label);

  final String label;

  static TaskStatus fromLabel(String label) {
    return TaskStatus.values.firstWhere(
      (status) => status.label == label,
      orElse: () => TaskStatus.todo,
    );
  }
}

class Task {
  const Task({
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.blockedBy,
  });

  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;
  final String? blockedBy;

  Task copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    String? blockedBy,
    bool clearBlockedBy = false,
  }) {
    return Task(
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedBy: clearBlockedBy ? null : blockedBy ?? this.blockedBy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'status': status.label,
      'blockedBy': blockedBy,
    };
  }

  factory Task.fromMap(Map<dynamic, dynamic> map) {
    return Task(
      title: (map['title'] as String? ?? '').trim(),
      description: (map['description'] as String? ?? '').trim(),
      dueDate: DateTime.tryParse(map['dueDate'] as String? ?? '') ?? DateTime.now(),
      status: TaskStatus.fromLabel(map['status'] as String? ?? TaskStatus.todo.label),
      blockedBy: map['blockedBy'] as String?,
    );
  }
}
