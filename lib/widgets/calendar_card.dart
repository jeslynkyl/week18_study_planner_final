import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import 'date_switcher.dart';

class CalendarCard extends StatefulWidget {
  const CalendarCard({super.key});

  @override
  State<CalendarCard> createState() => _CalendarCardState();
}

class _CalendarCardState extends State<CalendarCard> {
  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _rowHeight = 46.0;
  static const _hasTasksTint = Color(0xFFE3EAD3);
  static const _allDoneTint = Color(0xFFBCD3B4);

  late DateTime _visibleMonth;
  // The selected day we last built for; used to detect outside changes.
  DateTime? _lastSelected;
  // Which way we moved, so the slide matches the arrow or swipe.
  bool _forward = true;

  @override
  void initState() {
    super.initState();
    final selected = context.read<TaskProvider>().selectedDate;
    _visibleMonth = DateTime(selected.year, selected.month);
  }

  void _setMonth(DateTime month) {
    final target = DateTime(month.year, month.month);
    if (target == _visibleMonth) return;
    setState(() {
      _forward = target.isAfter(_visibleMonth);
      _visibleMonth = target;
    });
  }

  // DateTime normalizes month 0 / 13, so the arrows need no special cases.
  void _changeMonth(int delta) =>
      _setMonth(DateTime(_visibleMonth.year, _visibleMonth.month + delta));

  void _goToday(TaskProvider store) {
    final today = dateOnly(DateTime.now());
    store.selectDate(today);
    _setMonth(today);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TaskProvider>();
    final today = dateOnly(DateTime.now());

    final selectedNow = store.selectedDate;
    if (_lastSelected == null || !isSameDay(_lastSelected!, selectedNow)) {
      final month = DateTime(selectedNow.year, selectedNow.month);
      if (_lastSelected != null && month != _visibleMonth) {
        _forward = month.isAfter(_visibleMonth);
      }
      _lastSelected = selectedNow;
      _visibleMonth = month;
    }

    // The grid starts on the Monday on or before the 1st (weekday: Mon = 1).
    final first = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final gridStart = DateTime(
      first.year,
      first.month,
      1 - (first.weekday - 1),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFEFF4E6)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(store),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in _weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color.fromARGB(137, 1, 46, 13),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          // Swipe left/right on the grid to change month.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragEnd: (details) {
              final v = details.primaryVelocity ?? 0;
              if (v < -250) _changeMonth(1);
              if (v > 250) _changeMonth(-1);
            },
            child: SlideFadeSwitcher(
              day: _visibleMonth,
              forward: _forward,
              distance: 0.25,
              child: Column(
                children: [
                  for (var week = 0; week < 6; week++)
                    SizedBox(
                      height: _rowHeight,
                      child: Row(
                        children: [
                          for (var i = 0; i < 7; i++)
                            Expanded(
                              child: _buildDayCell(
                                store,
                                DateTime(
                                  gridStart.year,
                                  gridStart.month,
                                  gridStart.day + week * 7 + i,
                                ),
                                today,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Badge (jumps to today) + month title + round previous / next buttons.
  Widget _buildHeader(TaskProvider store) {
    return Row(
      children: [
        Tooltip(
          message: 'Go to today',
          child: Material(
            color: Colors.white,
            shape: const CircleBorder(),
            elevation: 1,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _goToday(store),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.today, color: AppColors.forest),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: SlideFadeSwitcher(
              day: _visibleMonth,
              forward: _forward,
              distance: 0.2,
              child: Text(
                '${monthName(_visibleMonth.month)} ${_visibleMonth.year}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ),
        _RoundArrow(
          tooltip: 'Previous month',
          icon: Icons.chevron_left,
          onTap: () => _changeMonth(-1),
        ),
        const SizedBox(width: 8),
        _RoundArrow(
          tooltip: 'Next month',
          icon: Icons.chevron_right,
          onTap: () => _changeMonth(1),
        ),
      ],
    );
  }

  Widget _buildDayCell(TaskProvider store, DateTime day, DateTime today) {
    final inMonth = day.month == _visibleMonth.month;
    final selected = isSameDay(day, store.selectedDate);
    final isToday = isSameDay(day, today);
    final total = store.totalCount(day);
    final done = store.doneCount(day);
    final allDone = total > 0 && done == total;

    Color? fill;
    if (selected) {
      fill = AppColors.forest;
    } else if (total > 0) {
      fill = allDone ? _allDoneTint : _hasTasksTint;
    }
    final textColor = selected
        ? Colors.white
        : inMonth
        ? Colors.black87
        : Colors.black26;
    final dotColor = selected ? Colors.white : AppColors.forest;

    return Semantics(
      button: true,
      selected: selected,
      label:
          '${weekdayName(day.weekday)}, ${monthName(day.month)} ${day.day}, '
          '${total == 0 ? 'no tasks' : '$done of $total tasks done'}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => store.selectDate(day),
        child: Center(
          // AnimatedContainer eases the color / ring change in 200 ms.
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: isToday && !selected
                  ? Border.all(color: AppColors.forest, width: 1.5)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.day}',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.1,
                    fontWeight: selected || isToday
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: textColor,
                  ),
                ),
                SizedBox(
                  height: 5,
                  child: total == 0
                      ? null
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < (total > 3 ? 3 : total); i++)
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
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

// Outlined round arrow button, like the references.
class _RoundArrow extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  const _RoundArrow({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.forest.withValues(alpha: 0.35)),
          ),
          child: Icon(icon, size: 22, color: AppColors.forest),
        ),
      ),
    );
  }
}
