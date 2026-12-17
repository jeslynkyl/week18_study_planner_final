import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';

class SlideFadeSwitcher extends StatelessWidget {
  final DateTime day;
  final bool forward;
  final Widget child;
  final double distance;

  const SlideFadeSwitcher({
    super.key,
    required this.day,
    required this.forward,
    required this.child,
    this.distance = 0.3,
  });

  @override
  Widget build(BuildContext context) {
    // The key tells AnimatedSwitcher "this is different content":
    //when it changes, the old child animates out and the new child animates in.
    final currentKey = ValueKey<DateTime>(dateOnly(day));
    final dir = forward ? 1.0 : -1.0;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (widget, animation) {
        // The same builder runs for the entering AND the leaving child.
        // Entering starts on the side we are moving toward; leaving exits to the opposite side.
        final entering = widget.key == currentKey;
        final start = Offset(entering ? dir * distance : -dir * distance, 0);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: start,
              end: Offset.zero,
            ).animate(animation),
            child: widget,
          ),
        );
      },
      child: KeyedSubtree(key: currentKey, child: child),
    );
  }
}

/// "<  Today  >" row for moving through days one at a time.
class DateSwitcher extends StatelessWidget {
  final DateTime date;
  final bool forward;

  /// Called with -1 (previous day) or +1 (next day).
  final ValueChanged<int> onShift;

  /// Called when the "Today" button is tapped.
  final VoidCallback onToday;

  const DateSwitcher({
    super.key,
    required this.date,
    required this.forward,
    required this.onShift,
    required this.onToday,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isToday = isSameDay(date, DateTime.now());

    return Row(
      children: [
        IconButton(
          tooltip: 'Previous day',
          onPressed: () => onShift(-1),
          icon: const Icon(
            Icons.chevron_left,
            size: 32,
            color: AppColors.forest,
          ),
        ),
        Expanded(
          // The label slides and fades when the day changes.
          child: SlideFadeSwitcher(
            day: date,
            forward: forward,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(relativeDayLabel(date), style: t.titleMedium),
                    // A shortcut back to today, shown only when away from it.
                    if (!isToday) ...[
                      const SizedBox(width: 8),
                      _TodayPill(onTap: onToday),
                    ],
                  ],
                ),
                Text(formatDate(date), style: t.bodySmall),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Next day',
          onPressed: () => onShift(1),
          icon: const Icon(
            Icons.chevron_right,
            size: 32,
            color: AppColors.forest,
          ),
        ),
      ],
    );
  }
}

class _TodayPill extends StatelessWidget {
  final VoidCallback onTap;
  const _TodayPill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.forest,
      elevation: 3,
      shadowColor: Colors.black54,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      // InkWell adds the ripple so the pill reacts when pressed.
      child: InkWell(
        splashColor: Colors.white24,
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.today, size: 14, color: Colors.white),
              SizedBox(width: 4),
              Text(
                'Today',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
