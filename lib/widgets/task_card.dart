import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';

/// One task row: checkbox, title, subject tag and time.
/// It is stateless: it just draws the [Task] it is given,
/// calls [onToggle] when the checkbox is tapped, and offers Edit / Delete in a three-dot menu.
/// The provider owns the real data.
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.taskCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: task.done ? 'Mark as not done' : 'Mark as done',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.checkbox,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  // Show the check mark only when the task is done.
                  child: task.done
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  // A strike-through and lighter color make finished tasks easy to tell apart at a glance.
                  style: t.titleMedium?.copyWith(
                    decoration: task.done ? TextDecoration.lineThrough : null,
                    color: task.done
                        ? AppColors.titleGreen.withValues(alpha: 0.6)
                        : null,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: task.subject.color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    task.subject.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: task.subject.textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Time on top, three-dot menu below. The menu sits at the far right,
          //away from the checkbox on the far left, so "done" and "edit / delete" are never tapped by mistake.
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatTime(task.time), style: t.bodyMedium),
              const SizedBox(height: 2),
              SizedBox(
                width: 36,
                height: 32,
                child: PopupMenuButton<_TaskAction>(
                  tooltip: 'Task options',
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.more_vert,
                    size: 22,
                    color: AppColors.forest.withValues(alpha: 0.8),
                  ),
                  color: AppColors.background,
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  onSelected: (action) {
                    switch (action) {
                      case _TaskAction.edit:
                        onEdit();
                      case _TaskAction.delete:
                        onDelete();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: _TaskAction.edit,
                      child: _MenuRow(
                        icon: Icons.edit_outlined,
                        label: 'Edit',
                        color: AppColors.forest,
                      ),
                    ),
                    PopupMenuItem(
                      value: _TaskAction.delete,
                      child: _MenuRow(
                        icon: Icons.delete_outline,
                        label: 'Delete',
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// The two choices in the three-dot menu.
enum _TaskAction { edit, delete }

// One menu row: icon + label in the same color.
class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: color)),
      ],
    );
  }
}
