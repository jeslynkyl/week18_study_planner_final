import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import 'progress_stats.dart';

/// Small achievement shown on the Profile screen.
class Milestone {
  final String title;
  final String description;
  final IconData icon;
  final int current;
  final int target;
  final String unit;

  const Milestone({
    required this.title,
    required this.description,
    required this.icon,
    required this.current,
    required this.target,
    required this.unit,
  });

  bool get earned => current >= target;

  /// Progress text such as "3 / 10 tasks" (capped at the target).
  String get progressText =>
      '${current > target ? target : current} / $target $unit';
}

/// Works out every milestone from the task list (pure, easy to test).
List<Milestone> computeMilestones(List<Task> tasks) {
  final done = tasks.where((t) => t.done).length;
  final perfect = perfectDays(tasks).length;
  final best = longestStreak(tasks);
  final subjects = tasks.map((t) => t.subject.id).toSet().length;

  return [
    Milestone(
      title: 'First Step',
      description: 'Finish your very first task.',
      icon: Icons.flag_outlined,
      current: done,
      target: 1,
      unit: 'task',
    ),
    Milestone(
      title: 'Task Master',
      description: 'Finish 10 tasks in total.',
      icon: Icons.workspace_premium_outlined,
      current: done,
      target: 10,
      unit: 'tasks',
    ),
    Milestone(
      title: 'Perfect Day',
      description: 'Finish every task planned for a single day.',
      icon: Icons.verified_outlined,
      current: perfect,
      target: 1,
      unit: 'day',
    ),
    Milestone(
      title: 'On a Roll',
      description: 'Keep a 3-day streak of perfect days.',
      icon: Icons.local_fire_department_outlined,
      current: best,
      target: 3,
      unit: 'days',
    ),
    Milestone(
      title: 'Planner',
      description: 'Plan at least 5 tasks.',
      icon: Icons.edit_calendar_outlined,
      current: tasks.length,
      target: 5,
      unit: 'tasks',
    ),
    Milestone(
      title: 'Well Rounded',
      description: 'Plan tasks in 3 different subjects.',
      icon: Icons.category_outlined,
      current: subjects,
      target: 3,
      unit: 'subjects',
    ),
  ];
}
