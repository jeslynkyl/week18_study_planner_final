import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/snack.dart';
import 'add_task_sheet.dart';
import 'task_card.dart';

/// A list of task cards that supports tick, swipe-to-delete and an empty state.
class TaskList extends StatelessWidget {
  final List<Task> tasks;
  final String emptyMessage;

  const TaskList({super.key, required this.tasks, required this.emptyMessage});

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return _EmptyState(message: emptyMessage);

    final store = context.read<TaskProvider>();
    final messenger = ScaffoldMessenger.of(context);

    return Column(
      children: [
        for (var i = 0; i < tasks.length; i++)
          _Rise(
            key: ValueKey(tasks[i].id),
            index: i,
            child: _row(context, store, messenger, tasks[i]),
          ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    TaskProvider store,
    ScaffoldMessengerState messenger,
    Task task,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      // Dismissible = swipe left to delete. The key must be unique and stable so Flutter knows which row was removed.
      child: Dismissible(
        key: ValueKey(task.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: AppColors.danger,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(Icons.delete_outline, color: Colors.white),
        ),
        // Ask before deleting so an accidental swipe cannot lose data.
        confirmDismiss: (_) => _confirmDelete(context, task),
        onDismissed: (_) => _removeWithUndo(store, messenger, task),
        child: TaskCard(
          task: task,
          onToggle: () => store.toggleDone(task.id),
          // Edit reopens the Add Task sheet, pre-filled.
          onEdit: () =>
              showAddTaskSheet(context, initialDate: task.date, task: task),
          // Delete from the menu follows the same flow as the swipe:
          // confirm first, then delete with an UNDO snackbar.
          onDelete: () async {
            if (await _confirmDelete(context, task)) {
              _removeWithUndo(store, messenger, task);
            }
          },
        ),
      ),
    );
  }

  // Shared by swipe and trash button so both behave identically.
  void _removeWithUndo(
    TaskProvider store,
    ScaffoldMessengerState messenger,
    Task task,
  ) {
    store.removeTask(task.id);
    showAppSnack(
      messenger,
      'Deleted "${task.title}"',
      action: SnackBarAction(
        label: 'UNDO',
        onPressed: () => store.restoreTask(task),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context, Task task) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"${task.title}" will be removed from your planner.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

// Friendly message shown when there are no tasks to display.
class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(Icons.event_available, size: 40, color: AppColors.forest),
          const SizedBox(height: 12),
          Text(message, style: t.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            'Tap the + button to add one.',
            style: t.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Rise extends StatelessWidget {
  final int index;
  final Widget child;
  const _Rise({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + (index > 6 ? 6 : index) * 45),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
