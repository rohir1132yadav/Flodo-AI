import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../models/task_entry.dart';
import '../services/draft_service.dart';
import '../services/task_storage_service.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider({
    required this.taskService,
    required this.draftService,
  });

  final TaskStorageService taskService;
  final DraftService draftService;

  final List<TaskEntry> _tasks = [];

  bool _isLoading = false;
  bool _isSaving = false;
  String _committedSearchQuery = '';

  List<TaskEntry> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String get committedSearchQuery => _committedSearchQuery;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _tasks
      ..clear()
      ..addAll(await taskService.fetchTasks());

    _isLoading = false;
    notifyListeners();
  }

  Future<void> createTask(Task task) async {
    if (_isSaving) {
      return;
    }

    _isSaving = true;
    notifyListeners();

    final created = await taskService.createTask(task);
    _tasks.add(created);
    _sortTasks();
    await draftService.clearDraft();

    _isSaving = false;
    notifyListeners();
  }

  Future<void> updateTask(TaskEntry entry, Task updatedTask) async {
    if (_isSaving) {
      return;
    }

    _isSaving = true;
    notifyListeners();

    final updatedEntry = entry.copyWith(task: updatedTask);
    await taskService.updateTask(updatedEntry);

    final index = _tasks.indexWhere((task) => task.id == entry.id);
    if (index != -1) {
      _tasks[index] = updatedEntry;
    }

    _sortTasks();
    _isSaving = false;
    notifyListeners();
  }

  Future<void> deleteTask(TaskEntry entry) async {
    await taskService.deleteTask(entry.id);
    _tasks.removeWhere((task) => task.id == entry.id);

    for (var i = 0; i < _tasks.length; i++) {
      final task = _tasks[i];
      if (task.task.blockedBy == entry.id) {
        final clearedTask = task.task.copyWith(clearBlockedBy: true);
        final updatedEntry = task.copyWith(task: clearedTask);
        _tasks[i] = updatedEntry;
        await taskService.updateTask(updatedEntry, simulateDelay: false);
      }
    }

    notifyListeners();
  }

  bool isTaskBlocked(TaskEntry entry) {
    final blockerId = entry.task.blockedBy;
    if (blockerId == null) {
      return false;
    }

    TaskEntry? blocker;
    for (final task in _tasks) {
      if (task.id == blockerId) {
        blocker = task;
        break;
      }
    }

    if (blocker == null) {
      return false;
    }

    return blocker.task.status != TaskStatus.done;
  }

  TaskEntry? blockerFor(TaskEntry entry) {
    final blockerId = entry.task.blockedBy;
    if (blockerId == null) {
      return null;
    }

    for (final task in _tasks) {
      if (task.id == blockerId) {
        return task;
      }
    }

    return null;
  }

  Map<String, dynamic>? loadDraft() {
    return draftService.loadDraft();
  }

  Future<void> saveDraft({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskStatus status,
    required String? blockedBy,
  }) {
    return draftService.saveDraft(
      title: title,
      description: description,
      dueDate: dueDate,
      status: status,
      blockedBy: blockedBy,
    );
  }

  void commitSearchQuery(String value) {
    _committedSearchQuery = value.trim();
    notifyListeners();
  }

  void _sortTasks() {
    _tasks.sort((a, b) {
      final dueDateComparison = a.task.dueDate.compareTo(b.task.dueDate);
      if (dueDateComparison != 0) {
        return dueDateComparison;
      }
      return a.task.title.toLowerCase().compareTo(b.task.title.toLowerCase());
    });
  }
}
