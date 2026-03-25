import 'task.dart';

class TaskEntry {
  const TaskEntry({
    required this.id,
    required this.task,
  });

  final String id;
  final Task task;

  TaskEntry copyWith({
    String? id,
    Task? task,
  }) {
    return TaskEntry(
      id: id ?? this.id,
      task: task ?? this.task,
    );
  }
}
