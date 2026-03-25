import 'package:hive/hive.dart';

import '../models/task.dart';

class DraftService {
  static const _draftBoxName = 'draft_box';
  static const _draftKey = 'new_task_draft';

  Box<dynamic>? _draftBox;

  Future<void> init() async {
    _draftBox = await Hive.openBox<dynamic>(_draftBoxName);
  }

  Future<void> saveDraft({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskStatus status,
    required String? blockedBy,
  }) async {
    final box = _requireBox();
    await box.put(_draftKey, {
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'status': status.label,
      'blockedBy': blockedBy,
    });
  }

  Map<String, dynamic>? loadDraft() {
    final box = _requireBox();
    final value = box.get(_draftKey);
    if (value is Map) {
      return Map<String, dynamic>.from(value.cast<String, dynamic>());
    }
    return null;
  }

  Future<void> clearDraft() async {
    final box = _requireBox();
    await box.delete(_draftKey);
  }

  Box<dynamic> _requireBox() {
    final box = _draftBox;
    if (box == null) {
      throw StateError('DraftService.init() must be called before use.');
    }
    return box;
  }
}
