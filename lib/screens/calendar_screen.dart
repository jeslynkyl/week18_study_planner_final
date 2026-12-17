import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/calendar_card.dart';
import '../widgets/date_switcher.dart';
import '../widgets/entrance_stagger.dart';
import '../widgets/task_list.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  // Remember the previous day to slide the list in the right direction.
  DateTime? _lastDate;
  // Remembers which way the date changed so the task list slides the same direction.
  bool _forward = true;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TaskProvider>();
    final selected = store.selectedDate;
    final t = Theme.of(context).textTheme;

    // Compare with the previous date to decide the slide direction (forward or back in time).
    if (_lastDate != null && !isSameDay(_lastDate!, selected)) {
      _forward = selected.isAfter(_lastDate!);
    }
    _lastDate = selected;

    return SafeArea(
      child: SingleChildScrollView(
        // Bottom space so the last task clears the nav bar and + button.
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 160),
        child: EntranceStagger(
          count: 4,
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
                      Text('Your Schedule', style: t.titleLarge),
                      Text(
                        'Pick a day to see what is planned',
                        style: t.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              reveal(
                1,
                const Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: CalendarCard(),
                ),
              ),
              reveal(
                2,
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DaySummary(date: selected),
                ),
              ),
              reveal(
                3,
                SlideFadeSwitcher(
                  day: selected,
                  forward: _forward,
                  child: TaskList(
                    tasks: store.tasksOn(selected),
                    emptyMessage: 'Nothing planned for this day.',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DaySummary extends StatelessWidget {
  final DateTime date;
  const _DaySummary({required this.date});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final store = context.watch<TaskProvider>();
    final total = store.totalCount(date);
    final done = store.doneCount(date);
    final progress = total == 0 ? 0.0 : done / total;
    final isToday = isSameDay(date, DateTime.now());

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${weekdayName(date.weekday)}, '
                    '${monthName(date.month)} ${date.day}',
                    style: t.titleMedium,
                  ),
                  Text(
                    isToday ? 'Today' : relativeDayLabel(date),
                    style: t.bodySmall,
                  ),
                ],
              ),
            ),
            // The pill cross-fades when the numbers change.
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Container(
                key: ValueKey('$done/$total'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: total > 0 && done == total
                      ? AppColors.forest
                      : AppColors.progressCard,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  total == 0
                      ? 'No tasks'
                      : done == total
                      ? 'All done'
                      : '$done of $total done',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: total > 0 && done == total
                        ? Colors.white
                        : AppColors.forest,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: AppColors.progressTrack,
              color: AppColors.progressFill,
            ),
          ),
        ),
      ],
    );
  }
}
