import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week14_static_ui/models/subject.dart';
import 'package:week14_static_ui/models/task.dart';
import 'package:week14_static_ui/utils/progress_stats.dart';

Task t(String id, DateTime date, {bool done = false, Subject? subject}) => Task(
  id: id,
  title: 'Task $id',
  subject: subject ?? Subject.mathematics,
  date: date,
  time: const TimeOfDay(hour: 9, minute: 0),
  done: done,
);

void main() {
  // Wednesday, 16 Dec 2026.
  final today = DateTime(2026, 12, 16);

  test('startOfWeek returns the Monday', () {
    expect(startOfWeek(today), DateTime(2026, 12, 14));
    expect(startOfWeek(DateTime(2026, 12, 20)), DateTime(2026, 12, 14)); // Sun
    expect(startOfWeek(DateTime(2026, 12, 14)), DateTime(2026, 12, 14)); // Mon
  });

  test('weekStats counts tasks per day and per subject', () {
    final tasks = [
      t('1', DateTime(2026, 12, 14), done: true),
      t('2', DateTime(2026, 12, 14)),
      t('3', DateTime(2026, 12, 16), done: true, subject: Subject.physics),
      t('4', DateTime(2026, 12, 21)), // next week: ignored
    ];
    final w = weekStats(tasks, today);
    expect(w.total, 3);
    expect(w.done, 2);
    expect(w.rate, closeTo(2 / 3, 0.001));
    expect(w.days.length, 7);
    expect(w.days[0].total, 2);
    expect(w.days[0].rate, 0.5);
    expect(w.days[2].done, 1);
    expect(w.days[6].total, 0);
    expect(w.subjects.first.subject, Subject.mathematics); // busiest first
    expect(w.subjects.length, 2);
  });

  test('empty week has zero rate and no subjects', () {
    final w = weekStats([], today);
    expect(w.total, 0);
    expect(w.rate, 0);
    expect(w.subjects, isEmpty);
  });

  test('streaks count consecutive fully finished days', () {
    final tasks = [
      t('1', DateTime(2026, 12, 12), done: true),
      t('2', DateTime(2026, 12, 13), done: true),
      t('3', DateTime(2026, 12, 14), done: true),
      // 15th has an unfinished task: breaks the run
      t('4', DateTime(2026, 12, 15)),
      t('5', DateTime(2026, 12, 16), done: true),
    ];
    expect(longestStreak(tasks), 3);
    // Today (16th) is perfect, yesterday is not -> current streak is 1.
    expect(currentStreak(tasks, today), 1);
  });

  test('an unfinished today does not kill a running streak', () {
    final tasks = [
      t('1', DateTime(2026, 12, 14), done: true),
      t('2', DateTime(2026, 12, 15), done: true),
      t('3', DateTime(2026, 12, 16)), // today, not done yet
    ];
    expect(currentStreak(tasks, today), 2);
  });

  test('overdue counts only unfinished tasks before today', () {
    final tasks = [
      t('1', DateTime(2026, 12, 14)),
      t('2', DateTime(2026, 12, 15), done: true),
      t('3', DateTime(2026, 12, 16)),
      t('4', DateTime(2026, 12, 17)),
    ];
    expect(overdueCount(tasks, today), 1);
  });
}
