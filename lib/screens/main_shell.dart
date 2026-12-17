import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../widgets/add_fab.dart';
import '../widgets/add_task_sheet.dart';
import '../widgets/bottom_nav_pill.dart';
import 'calendar_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // Local UI state: which tab is showing. setState is enough here because
  // no other widget needs to know about it.
  int _index = 0;

  // Scroll-reactive bar: true while the nav bar is tucked out of the way.
  bool _barHidden = false;

  // Listens to every vertical scroll inside the tabs. Scrolling down hides
  // the bar (more room for tasks); scrolling up brings it back.
  bool _onScroll(UserScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    final hide = switch (n.direction) {
      ScrollDirection.reverse => true, // finger moves up, content goes down
      ScrollDirection.forward => false,
      ScrollDirection.idle => _barHidden, // keep the current state
    };
    if (hide != _barHidden) setState(() => _barHidden = hide);
    return false; // let other listeners see it too
  }

  void _onNavTap(int i) {
    setState(() {
      _index = i;
      _barHidden = false; // always show the bar after changing tab
    });
  }

  void _openAddTask() {
    final store = context.read<TaskProvider>();
    showAddTaskSheet(context, initialDate: store.selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/background.png', fit: BoxFit.cover),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.scale(scale: 0.98 + 0.02 * t, child: child),
            ),
            child: NotificationListener<UserScrollNotification>(
              onNotification: _onScroll,
              child: IndexedStack(
                index: _index,
                children: [
                  const HomeScreen(),
                  // Built only while open, so it animates in each visit.
                  if (_index == 1)
                    const CalendarScreen()
                  else
                    const SizedBox.shrink(),
                  // Built only while open, so its bars and numbers animate
                  // in every time the tab is opened.
                  if (_index == 2)
                    const ProgressScreen()
                  else
                    const SizedBox.shrink(),
                  if (_index == 3)
                    const ProfileScreen()
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ),

          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            right: 24,
            bottom: _barHidden ? 32 : 100,
            // The + button shrinks away on the Profile tab.
            child: AnimatedScale(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              scale: _index == 3 ? 0 : 1,
              child: IgnorePointer(
                ignoring: _index == 3,
                child: AddFab(onPressed: _openAddTask),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 24,
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              offset: _barHidden ? const Offset(0, 1.8) : Offset.zero,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _barHidden ? 0 : 1,
                child: IgnorePointer(
                  ignoring: _barHidden,
                  child: BottomNavPill(activeIndex: _index, onTap: _onNavTap),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
