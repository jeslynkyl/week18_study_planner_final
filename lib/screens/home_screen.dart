import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../utils/date_helpers.dart';
import '../widgets/app_header.dart';
import '../widgets/date_switcher.dart';
import '../widgets/progress_card.dart';
import '../widgets/task_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Remember the previous day so we can tell which way the user moved and
  // slide the content the same way.
  late DateTime _lastDate = dateOnly(DateTime.now());
  bool _forward = true;

  // Moves the viewed day by [delta] days (-1 or +1).
  void _shift(TaskProvider store, int delta) {
    final d = store.selectedDate;
    // DateTime(y, m, d + n) handles month ends and leap years for us.
    store.selectDate(DateTime(d.year, d.month, d.day + delta));
  }

  @override
  Widget build(BuildContext context) {
    // watch = rebuild this screen whenever the task list or day changes.
    final store = context.watch<TaskProvider>();
    final selected = store.selectedDate;

    if (!isSameDay(_lastDate, selected)) {
      _forward = selected.isAfter(_lastDate);
      _lastDate = selected;
    }
    final isToday = isSameDay(selected, DateTime.now());

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Column(
          children: [
            const AppHeader(),
            const SizedBox(height: 8),
            DateSwitcher(
              date: selected,
              forward: _forward,
              onShift: (delta) => _shift(store, delta),
              onToday: () => store.selectDate(DateTime.now()),
            ),
            const SizedBox(height: 8),
            ProgressCard(date: selected),
            const SizedBox(height: 20),
            // Expanded + SingleChildScrollView = the list scrolls while the
            // header and progress card stay in place.
            Expanded(
              child: SingleChildScrollView(
                // Extra bottom padding so the last task is not hidden behind
                // the floating "+" button and nav bar.
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 160),
                // The task list slides and fades when the day changes.
                child: SlideFadeSwitcher(
                  day: selected,
                  forward: _forward,
                  child: TaskList(
                    tasks: store.tasksOn(selected),
                    emptyMessage: isToday
                        ? 'No tasks planned for today.'
                        : 'No tasks planned for this day.',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
