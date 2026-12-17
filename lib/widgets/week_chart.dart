import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../utils/progress_stats.dart';

/// Seven rounded bars, Monday to Sunday.
/// Each bar fills up to the share of that day's tasks that are done.
/// Today's bar and date are highlighted.
class WeekChart extends StatelessWidget {
  final List<DayStat> days;
  const WeekChart({super.key, required this.days});

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  // Bars are scaled against the week's best day, so the tallest bar always fills the chart.
  static const _barHeight = 150.0;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < days.length; i++)
          Expanded(
            child: _Bar(
              stat: days[i],
              letter: _letters[i],
              isToday: isSameDay(days[i].date, today),
              // Bars grow one after another.
              delayIndex: i,
            ),
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  final DayStat stat;
  final String letter;
  final bool isToday;
  final int delayIndex;
  const _Bar({
    required this.stat,
    required this.letter,
    required this.isToday,
    required this.delayIndex,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (stat.rate * 100).round();
    final fillColor = isToday ? AppColors.forest : AppColors.progressFill;
    final reduce = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label:
          '${weekdayName(stat.date.weekday)}: ${stat.done} of ${stat.total} '
          'tasks done',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: WeekChart._barHeight,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: stat.rate),
              duration: reduce
                  ? Duration.zero
                  : Duration(milliseconds: 500 + delayIndex * 70),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Container(
                height: WeekChart._barHeight * value,
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.topCenter,
                padding: const EdgeInsets.only(top: 8),
                // Show the percent only when the bar is tall enough.
                child: value > 0.22
                    ? Text(
                        '$percent%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Day letter and date. Today gets a dark circle.
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday ? AppColors.forest : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  letter,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: isToday ? Colors.white : Colors.black54,
                  ),
                ),
                Text(
                  '${stat.date.day}',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: isToday ? Colors.white : AppColors.titleGreen,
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
