import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../utils/progress_stats.dart';

class ActivityHeatmap extends StatelessWidget {
  final Map<DateTime, int> doneByDay;
  final int weeks;
  const ActivityHeatmap({super.key, required this.doneByDay, this.weeks = 12});

  static const _levels = [
    Color(0x99FFFFFF),
    Color(0xFFC8DBB8),
    Color(0xFF8FB08A),
    AppColors.progressFill,
  ];

  static Color colorFor(int count) =>
      _levels[count >= 3 ? 3 : (count < 0 ? 0 : count)];

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final firstWeek = addDays(startOfWeek(today), -7 * (weeks - 1));
    final reduce = MediaQuery.disableAnimationsOf(context);

    var total = 0;
    for (var c = 0; c < weeks; c++) {
      for (var r = 0; r < 7; r++) {
        total += doneByDay[addDays(firstWeek, c * 7 + r)] ?? 0;
      }
    }

    return Semantics(
      label: '$total tasks finished in the last $weeks weeks',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var c = 0; c < weeks; c++)
                Expanded(
                  child: Column(
                    children: [
                      for (var r = 0; r < 7; r++)
                        _cell(
                          addDays(firstWeek, c * 7 + r),
                          today,
                          column: c,
                          reduce: reduce,
                        ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text('Less', style: TextStyle(fontSize: 10)),
              const SizedBox(width: 6),
              for (final color in _levels)
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              const SizedBox(width: 6),
              const Text('More', style: TextStyle(fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cell(
    DateTime day,
    DateTime today, {
    required int column,
    required bool reduce,
  }) {
    final future = day.isAfter(today);
    final isToday = isSameDay(day, today);
    final count = doneByDay[day] ?? 0;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: AspectRatio(
        aspectRatio: 1,
        // Each column fades in a little after the one before it.
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: reduce
              ? Duration.zero
              : Duration(milliseconds: 250 + column * 40),
          curve: Curves.easeOut,
          builder: (_, v, child) => Opacity(opacity: v, child: child),
          child: Tooltip(
            message: future
                ? '${monthName(day.month)} ${day.day}'
                : '${monthName(day.month)} ${day.day}: $count done',
            child: Container(
              decoration: BoxDecoration(
                color: future
                    ? Colors.white.withValues(alpha: 0.2)
                    : colorFor(count),
                borderRadius: BorderRadius.circular(4),
                border: isToday
                    ? Border.all(color: AppColors.forest, width: 1.5)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
