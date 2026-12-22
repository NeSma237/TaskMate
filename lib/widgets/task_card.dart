import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

class TaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final void Function(String subTaskId) onToggleSubTask;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
    required this.onToggleSubTask,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _expanded = false;

  String _formatDueDate(DateTime due) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final diff = dueDay.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    if (diff < -1) return '${-diff}d overdue';
    if (diff < 7) return DateFormat('EEE').format(due);
    return DateFormat('MMM d').format(due);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final task = widget.task;
    final isOverdue = task.isOverdue;
    final isDueToday = task.isDueToday;

    final Color dueColor = task.isCompleted
        ? theme.colorScheme.onSurfaceVariant
        : isOverdue
            ? const Color(0xFFEF4444)
            : isDueToday
                ? const Color(0xFFF59E0B)
                : theme.colorScheme.onSurfaceVariant;

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          widget.onToggle();
          return false;
        }
        return true;
      },
      onDismissed: (_) => widget.onDelete(),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Color(0xFF10B981)),
            SizedBox(width: 8),
            Text(
              'Complete',
              style: TextStyle(
                color: Color(0xFF10B981),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Delete',
              style: TextStyle(
                color: Color(0xFFEF4444),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
          ],
        ),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Priority indicator bar
                Container(
                  width: 4.5,
                  color: task.isCompleted
                      ? Colors.grey.withValues(alpha: 0.35)
                      : task.priority.color,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: widget.onToggle,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 24,
                                height: 24,
                                margin:
                                    const EdgeInsets.only(top: 1, right: 12),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: task.isCompleted
                                      ? task.priority.color
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: task.priority.color,
                                    width: 2,
                                  ),
                                ),
                                child: task.isCompleted
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 16,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: task.isCompleted
                                          ? theme.colorScheme.onSurfaceVariant
                                          : theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  if (task.notes.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      task.notes,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (task.subtasks.isNotEmpty)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  _expanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() => _expanded = !_expanded);
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.only(left: 36),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _Badge(
                                icon: task.category.icon,
                                label: task.category.label,
                                color: task.category.color,
                              ),
                              if (task.dueDate != null)
                                _Badge(
                                  icon: isOverdue
                                      ? Icons.warning_amber_rounded
                                      : Icons.calendar_today_rounded,
                                  label: _formatDueDate(task.dueDate!),
                                  color: dueColor,
                                ),
                              if (task.estimatedMinutes != null)
                                _Badge(
                                  icon: Icons.timer_outlined,
                                  label: '${task.estimatedMinutes}m',
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              if (task.subtasks.isNotEmpty)
                                _Badge(
                                  icon: Icons.checklist_rounded,
                                  label:
                                      '${task.subtasks.where((s) => s.isCompleted).length}/${task.subtasks.length}',
                                  color: theme.colorScheme.primary,
                                ),
                            ],
                          ),
                        ),
                        if (_expanded && task.subtasks.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.only(left: 32),
                            child: Column(
                              children: task.subtasks.map((sub) {
                                return InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => widget.onToggleSubTask(sub.id),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 5,
                                      horizontal: 4,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          sub.isCompleted
                                              ? Icons.check_box_rounded
                                              : Icons
                                                  .check_box_outline_blank_rounded,
                                          size: 18,
                                          color: sub.isCompleted
                                              ? const Color(0xFF10B981)
                                              : theme
                                                  .colorScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            sub.title,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              decoration: sub.isCompleted
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                              color: sub.isCompleted
                                                  ? theme.colorScheme
                                                      .onSurfaceVariant
                                                  : theme.colorScheme.onSurface,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Badge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
