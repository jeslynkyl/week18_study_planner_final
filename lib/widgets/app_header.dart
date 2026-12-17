import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../utils/snack.dart';

/// Logo, app title, today's real date and a reminder bell.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    return Row(
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 60,
          height: 60,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Study Planner', style: t.titleLarge),
              // The date is read from the device clock instead of being
              // typed in, so it is always correct.
              Text('Today, ${monthName(now.month)} ${now.day}', style: t.bodySmall),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Reminders',
          iconSize: 36,
          onPressed: () => _showReminder(context),
          icon: const Icon(
            Icons.notifications_none,
            color: AppColors.forest,
          ),
        ),
      ],
    );
  }

  // Bell tap: tells the user how many tasks are left today.
  void _showReminder(BuildContext context) {
    final store = context.read<TaskProvider>();
    final today = dateOnly(DateTime.now());
    final left = store.totalCount(today) - store.doneCount(today);
    final message = store.totalCount(today) == 0
        ? 'You have no tasks planned for today.'
        : left == 0
        ? 'All tasks done today. Great job!'
        : 'You have $left task${left == 1 ? '' : 's'} left today.';
    showAppSnack(ScaffoldMessenger.of(context), message);
  }
}
