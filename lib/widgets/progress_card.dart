import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';

/// Shows how many of a day's tasks are done, with an animated bar.
/// It computes everything from the shared TaskProvider,
/// so ticking a task anywhere in the app moves this bar automatically.
class ProgressCard extends StatelessWidget {
  final DateTime date;
  const ProgressCard({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    final body = Theme.of(context).textTheme.bodyMedium;
    final store = context.watch<TaskProvider>();
    final total = store.totalCount(date);
    final done = store.doneCount(date);
    // Guard against dividing by zero when a day has no tasks.
    final progress = total == 0 ? 0.0 : done / total;
    final isToday = isSameDay(date, DateTime.now());
    final title = isToday
        ? "Today's Progress"
        : 'Progress for ${monthName(date.month)} ${date.day}';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.progressCard,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: body),
              Text(
                total == 0 ? 'No tasks yet' : '$done out of $total done',
                style: body,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            // TweenAnimationBuilder slides the bar smoothly to its new value
            // instead of jumping, which feels more polished.
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 300),
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: AppColors.progressTrack,
                color: AppColors.progressFill,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
