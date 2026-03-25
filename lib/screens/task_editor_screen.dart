import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../models/task_entry.dart';
import '../providers/task_provider.dart';

class TaskEditorScreen extends StatefulWidget {
  const TaskEditorScreen({
    super.key,
    this.entry,
  });

  final TaskEntry? entry;

  bool get isEditing => entry != null;

  @override
  State<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends State<TaskEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  TaskStatus _status = TaskStatus.todo;
  String? _blockedBy;
  bool _draftLoaded = false;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_persistDraftIfNeeded);
    _descriptionController.addListener(_persistDraftIfNeeded);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialValues();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final allTasks = provider.tasks;
    final existingId = widget.entry?.id;
    final blockerOptions = allTasks.where((task) => task.id != existingId).toList();
    final dropdownValue = blockerOptions.any((task) => task.id == _blockedBy) ? _blockedBy : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Task' : 'Create Task'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0E7490), Color(0xFF155E75)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isEditing ? 'Refine the details' : 'Capture the next important task',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.isEditing
                          ? 'Update status, timing, or dependencies without losing context.'
                          : 'Drafts auto-save while you type, so accidental back navigation will not wipe your work.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.86),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'Ship onboarding polish',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'A title is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the task, key context, and what done looks like.',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'A description is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _PickerTile(
                label: 'Due Date',
                value: _formatDate(_dueDate),
                icon: Icons.calendar_month_rounded,
                onTap: () async {
                  final selectedDate = await showDatePicker(
                    context: context,
                    initialDate: _dueDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );

                  if (selectedDate != null) {
                    setState(() => _dueDate = selectedDate);
                    _persistDraftIfNeeded();
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TaskStatus>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: TaskStatus.values
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() => _status = value);
                  _persistDraftIfNeeded();
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                value: dropdownValue,
                decoration: const InputDecoration(
                  labelText: 'Blocked By (Optional)',
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('No dependency'),
                  ),
                  ...blockerOptions.map(
                    (task) => DropdownMenuItem<String?>(
                      value: task.id,
                      child: Text(task.task.title),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _blockedBy = value);
                  _persistDraftIfNeeded();
                },
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: provider.isSaving ? null : _submit,
                icon: provider.isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : Icon(widget.isEditing ? Icons.save_rounded : Icons.add_task_rounded),
                label: Text(
                  provider.isSaving
                      ? (widget.isEditing ? 'Saving changes...' : 'Creating task...')
                      : (widget.isEditing ? 'Save Changes' : 'Create Task'),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(58),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _loadInitialValues() async {
    if (!mounted || _draftLoaded) {
      return;
    }

    if (widget.entry case final entry?) {
      final task = entry.task;
      _titleController.text = task.title;
      _descriptionController.text = task.description;
      _dueDate = task.dueDate;
      _status = task.status;
      _blockedBy = task.blockedBy;
      setState(() => _draftLoaded = true);
      return;
    }

    final draft = context.read<TaskProvider>().loadDraft();
    if (draft == null) {
      setState(() => _draftLoaded = true);
      return;
    }

    _titleController.text = draft['title'] as String? ?? '';
    _descriptionController.text = draft['description'] as String? ?? '';
    _dueDate = DateTime.tryParse(draft['dueDate'] as String? ?? '') ?? _dueDate;
    _status = TaskStatus.fromLabel(draft['status'] as String? ?? TaskStatus.todo.label);
    _blockedBy = draft['blockedBy'] as String?;

    setState(() => _draftLoaded = true);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<TaskProvider>();
    final validBlockedBy = provider.tasks.any(
      (entry) => entry.id == _blockedBy && entry.id != widget.entry?.id,
    )
        ? _blockedBy
        : null;
    final task = Task(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueDate: DateTime(_dueDate.year, _dueDate.month, _dueDate.day),
      status: _status,
      blockedBy: validBlockedBy,
    );

    if (widget.entry case final entry?) {
      await provider.updateTask(entry, task);
    } else {
      await provider.createTask(task);
    }

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();
  }

  Future<void> _persistDraftIfNeeded() async {
    if (!_draftLoaded || widget.isEditing) {
      return;
    }

    await context.read<TaskProvider>().saveDraft(
          title: _titleController.text,
          description: _descriptionController.text,
          dueDate: _dueDate,
          status: _status,
          blockedBy: _blockedBy,
        );
  }

  String _formatDate(DateTime value) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${value.day} ${months[value.month - 1]} ${value.year}';
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Icon(icon),
        ),
        child: Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
