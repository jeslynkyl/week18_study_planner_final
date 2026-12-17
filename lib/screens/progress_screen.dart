import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../utils/progress_stats.dart';
import '../widgets/entrance_stagger.dart';
import '../widgets/week_chart.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  // 0 = this week, -1 = last week, +1 = next week ...
  int _weekOffset = 0;

  // Monday of the week being viewed (weeks start on Monday in the whole app).
  DateTime get _weekStart =>
      addDays(startOfWeek(DateTime.now()), _weekOffset * 7);

  String _short(DateTime d) => '${monthName(d.month).substring(0, 3)} ${d.day}';

  String get _weekTitle => switch (_weekOffset) {
    0 => 'This Week',
    -1 => 'Last Week',
    1 => 'Next Week',
    _ => 'Week of ${_short(_weekStart)}',
  };

  @override
  Widget build(BuildContext context) {
    // watch: ticking or adding a task anywhere updates these numbers.
    final tasks = context.watch<TaskProvider>().allTasks;
    final now = DateTime.now();
    // All numbers are derived from the task list by pure functions in progress_stats.dart,
    // which makes them easy to unit-test.
    final week = weekStats(tasks, _weekStart);
    final t = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        // Bottom space so the last card clears the nav bar and + button.
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 160),
        child: EntranceStagger(
          count: 6,
          builder: (context, reveal) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              reveal(
                0,
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your Progress', style: t.titleLarge),
                      Text('See how much you finished', style: t.bodySmall),
                    ],
                  ),
                ),
              ),
              reveal(
                1,
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _WeekSwitcher(
                    title: _weekTitle,
                    range: '${_short(week.start)} - ${_short(week.end)}',
                    onPrevious: () => setState(() => _weekOffset--),
                    onNext: () => setState(() => _weekOffset++),
                    onThisWeek: _weekOffset == 0
                        ? null
                        : () => setState(() => _weekOffset = 0),
                  ),
                ),
              ),
              reveal(
                2,
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  // Key by week so the bars re-grow when the week changes.
                  child: _Card(
                    key: ValueKey(week.start),
                    child: _Overview(week: week),
                  ),
                ),
              ),
              reveal(
                3,
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          icon: Icons.check_circle_outline,
                          value: '${week.done}',
                          label: 'Done',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatTile(
                          icon: Icons.pending_actions_outlined,
                          value: '${week.total - week.done}',
                          label: 'To do',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatTile(
                          icon: Icons.event_busy_outlined,
                          // Overdue looks at ALL tasks, not just this week.
                          value: '${overdueCount(tasks, now)}',
                          label: 'Overdue',
                          warn: overdueCount(tasks, now) > 0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              reveal(
                4,
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _Card(
                    key: ValueKey('subjects-${week.start}'),
                    child: _SubjectAnalytics(week: week),
                  ),
                ),
              ),
              reveal(
                5,
                Row(
                  children: [
                    Expanded(
                      child: _StreakTile(
                        label: 'Current streak',
                        days: currentStreak(tasks, now),
                        icon: Icons.local_fire_department_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StreakTile(
                        label: 'Best streak',
                        days: longestStreak(tasks),
                        icon: Icons.emoji_events_outlined,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.taskCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}

class _WeekSwitcher extends StatelessWidget {
  final String title;
  final String range;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback? onThisWeek;
  const _WeekSwitcher({
    required this.title,
    required this.range,
    required this.onPrevious,
    required this.onNext,
    required this.onThisWeek,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        IconButton(
          tooltip: 'Previous week',
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left, color: AppColors.forest),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Column(
              key: ValueKey(title + range),
              children: [
                Text(title, style: t.titleMedium),
                Text(range, style: t.bodySmall),
              ],
            ),
          ),
        ),
        // Shown only when you are not on the current week.
        SizedBox(
          width: 48,
          child: onThisWeek == null
              ? null
              : IconButton(
                  tooltip: 'Back to this week',
                  onPressed: onThisWeek,
                  icon: const Icon(Icons.today, color: AppColors.forest),
                ),
        ),
        IconButton(
          tooltip: 'Next week',
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right, color: AppColors.forest),
        ),
      ],
    );
  }
}

// Big completion rate plus the seven day bars.
class _Overview extends StatelessWidget {
  final WeekStats week;
  const _Overview({required this.week});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final percent = (week.rate * 100).round();
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Completion rate', style: t.bodyMedium),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // The number counts up from 0.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: percent.toDouble()),
              duration: reduce
                  ? Duration.zero
                  : const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => Text(
                '${v.round()}%',
                style: const TextStyle(
                  fontSize: 40,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: AppColors.forest,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                week.total == 0
                    ? 'No tasks this week'
                    : '${week.done} of ${week.total} tasks done',
                style: t.bodyMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        WeekChart(days: week.days),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool warn;
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    this.warn = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = warn ? AppColors.danger : AppColors.forest;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.progressCard,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

// "Study Analytics": one bar per subject used this week.
class _SubjectAnalytics extends StatelessWidget {
  final WeekStats week;
  const _SubjectAnalytics({required this.week});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Study Analytics', style: t.titleMedium),
        const SizedBox(height: 12),
        if (week.subjects.isEmpty)
          Text('Add tasks to see your subjects here.', style: t.bodyMedium)
        else
          for (final s in week.subjects)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  // Small tag in the subject's own color.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: s.subject.color,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        s.subject.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: s.subject.textColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: s.rate),
                        duration: reduce
                            ? Duration.zero
                            : const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 10,
                          backgroundColor: AppColors.progressTrack,
                          color: s.subject.textColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 64,
                    child: Text(
                      '${s.done}/${s.total}  ${(s.rate * 100).round()}%',
                      textAlign: TextAlign.end,
                      style: t.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _StreakTile extends StatelessWidget {
  final String label;
  final int days;
  final IconData icon;
  const _StreakTile({
    required this.label,
    required this.days,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: t.bodySmall?.copyWith(color: Colors.white70),
                ),
                Text(
                  days == 1 ? '1 day' : '$days days',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
