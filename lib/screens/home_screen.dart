import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../models/task_entry.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';
import 'task_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _liveSearchQuery = '';
  TaskStatus? _statusFilter;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.tasks;
    final filteredTasks = _applyFilters(tasks);
    final blockedCount = tasks.where(provider.isTaskBlocked).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('New Task'),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFE2F3F8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HeroPanel(
                              totalTasks: tasks.length,
                              blockedCount: blockedCount,
                              doneCount: tasks.where((task) => task.task.status == TaskStatus.done).length,
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Search by title',
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: _liveSearchQuery.isEmpty
                                    ? null
                                    : IconButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          _onSearchChanged('');
                                        },
                                        icon: const Icon(Icons.close_rounded),
                                      ),
                              ),
                              onChanged: _onSearchChanged,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                FilterChip(
                                  label: const Text('All Statuses'),
                                  selected: _statusFilter == null,
                                  onSelected: (_) => setState(() => _statusFilter = null),
                                ),
                                ...TaskStatus.values.map(
                                  (status) => FilterChip(
                                    label: Text(status.label),
                                    selected: _statusFilter == status,
                                    onSelected: (_) => setState(() => _statusFilter = status),
                                  ),
                                ),
                              ],
                            ),
                            if (provider.committedSearchQuery.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                'Debounced search committed for "${provider.committedSearchQuery}"',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (filteredTasks.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _EmptyState(
                          hasFilters: _liveSearchQuery.isNotEmpty || _statusFilter != null,
                          onReset: () {
                            _searchController.clear();
                            setState(() {
                              _liveSearchQuery = '';
                              _statusFilter = null;
                            });
                            context.read<TaskProvider>().commitSearchQuery('');
                          },
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index.isOdd) {
                                return const SizedBox(height: 14);
                              }

                              final taskIndex = index ~/ 2;
                              final entry = filteredTasks[taskIndex];
                              final blocker = provider.blockerFor(entry);
                              final isBlocked = provider.isTaskBlocked(entry);

                              return Dismissible(
                                key: ValueKey(entry.id),
                                direction: DismissDirection.endToStart,
                                confirmDismiss: (_) => _confirmDelete(context, entry),
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.symmetric(horizontal: 24),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDC2626),
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                  child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                                ),
                                child: TaskCard(
                                  entry: entry,
                                  searchQuery: _liveSearchQuery,
                                  isBlocked: isBlocked,
                                  blockerTitle: blocker?.task.title,
                                  onTap: () => _openEditor(context, entry: entry),
                                ),
                              );
                            },
                            childCount: filteredTasks.isEmpty ? 0 : (filteredTasks.length * 2) - 1,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  List<TaskEntry> _applyFilters(List<TaskEntry> tasks) {
    final searchQuery = _liveSearchQuery.trim().toLowerCase();

    return tasks.where((entry) {
      final matchesSearch =
          searchQuery.isEmpty || entry.task.title.toLowerCase().contains(searchQuery);
      final matchesStatus = _statusFilter == null || entry.task.status == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _onSearchChanged(String value) {
    setState(() => _liveSearchQuery = value);

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) {
        return;
      }
      context.read<TaskProvider>().commitSearchQuery(value);
    });
  }

  Future<void> _openEditor(BuildContext context, {TaskEntry? entry}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TaskEditorScreen(entry: entry),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, TaskEntry entry) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete task?'),
          content: Text(
            'Remove "${entry.task.title}" from the board? This also clears any dependency links pointing to it.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true && context.mounted) {
      await context.read<TaskProvider>().deleteTask(entry);
    }

    return shouldDelete;
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.totalTasks,
    required this.blockedCount,
    required this.doneCount,
  });

  final int totalTasks;
  final int blockedCount;
  final int doneCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: const LinearGradient(
          colors: [Color(0xFF10243E), Color(0xFF0E7490)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x220F172A),
            blurRadius: 28,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Task Flow, but calmer.',
            style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            'Track work, dependencies, and progress without losing drafts or momentum.',
            style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.82),
                ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Total',
                  value: '$totalTasks',
                  color: const Color(0xFFE0F2FE),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  label: 'Blocked',
                  value: '$blockedCount',
                  color: const Color(0xFFFFEDD5),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  label: 'Done',
                  value: '$doneCount',
                  color: const Color(0xFFDCFCE7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF475569),
                ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasFilters,
    required this.onReset,
  });

  final bool hasFilters;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Icons.assignment_turned_in_rounded,
                size: 42,
                color: Color(0xFF0E7490),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              hasFilters ? 'No tasks match those filters.' : 'No tasks yet.',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              hasFilters
                  ? 'Try another search term or clear the active status filter.'
                  : 'Create your first task to start tracking work, due dates, and dependencies.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (hasFilters) ...[
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: onReset,
                child: const Text('Clear Filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
