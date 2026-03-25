import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../models/task_entry.dart';
import 'highlighted_text.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.entry,
    required this.searchQuery,
    required this.isBlocked,
    required this.blockerTitle,
    required this.onTap,
  });

  final TaskEntry entry;
  final String searchQuery;
  final bool isBlocked;
  final String? blockerTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final task = entry.task;
    final statusColor = _statusColor(task.status);
    final background = isBlocked ? const Color(0xFFF3F4F6) : Colors.white;
    final border = isBlocked ? const Color(0xFFD1D5DB) : const Color(0xFFE3EAF4);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: isBlocked ? Colors.transparent : const Color(0x140F172A),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: HighlightedText(
                        text: task.title,
                        query: searchQuery,
                        baseStyle: theme.textTheme.titleLarge?.copyWith(
                          color: isBlocked ? const Color(0xFF6B7280) : const Color(0xFF10243E),
                        ),
                        highlightColor: const Color(0xFFFDE68A),
                      ),
                    ),
                    const SizedBox(width: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Text(
                          task.status.label,
                          style: theme.textTheme.labelLarge?.copyWith(color: statusColor),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  task.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isBlocked ? const Color(0xFF808892) : const Color(0xFF526172),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _InfoPill(
                      icon: Icons.event_rounded,
                      label: DateFormat('EEE, d MMM').format(task.dueDate),
                      foreground: const Color(0xFF0E7490),
                      background: const Color(0xFFE0F2FE),
                    ),
                    if (isBlocked)
                      _InfoPill(
                        icon: Icons.lock_clock_rounded,
                        label: blockerTitle == null ? 'Blocked' : 'Blocked by $blockerTitle',
                        foreground: const Color(0xFF6B7280),
                        background: const Color(0xFFE5E7EB),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _statusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return const Color(0xFF2563EB);
      case TaskStatus.inProgress:
        return const Color(0xFFF59E0B);
      case TaskStatus.done:
        return const Color(0xFF059669);
    }
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
