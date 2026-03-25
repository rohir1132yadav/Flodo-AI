import 'package:hive/hive.dart';

import '../models/task.dart';
import '../models/task_entry.dart';

class TaskStorageService {
  static const _tasksBoxName = 'tasks_box';

  Box<dynamic>? _tasksBox;

  Future<void> init() async {
    _tasksBox = await Hive.openBox<dynamic>(_tasksBoxName);
  }

  Future<List<TaskEntry>> fetchTasks() async {
    final box = _requireBox();
    final tasks = <TaskEntry>[];

    for (final dynamic key in box.keys) {
      final rawValue = box.get(key);
      if (rawValue is Map) {
        tasks.add(TaskEntry(
          id: key.toString(),
          task: Task.fromMap(rawValue),
        ));
      }
    }

    tasks.sort((a, b) {
      final dueDateComparison = a.task.dueDate.compareTo(b.task.dueDate);
      if (dueDateComparison != 0) {
        return dueDateComparison;
      }
      return a.task.title.toLowerCase().compareTo(b.task.title.toLowerCase());
    });

    return tasks;
  }

  Future<TaskEntry> createTask(Task task) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    final box = _requireBox();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await box.put(id, task.toMap());
    return TaskEntry(id: id, task: task);
  }

  Future<void> updateTask(TaskEntry entry, {bool simulateDelay = true}) async {
    if (simulateDelay) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    final box = _requireBox();
    await box.put(entry.id, entry.task.toMap());
  }

  Future<void> deleteTask(String id) async {
    final box = _requireBox();
    await box.delete(id);
  }

  Box<dynamic> _requireBox() {
    final box = _tasksBox;
    if (box == null) {
      throw StateError('TaskStorageService.init() must be called before use.');
    }
    return box;
  }
}
