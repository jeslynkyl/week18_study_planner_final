import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week14_static_ui/models/subject.dart';
import 'package:week14_static_ui/models/task.dart';
import 'package:week14_static_ui/utils/milestones.dart';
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
  test('no tasks: nothing earned', () {
    final list = computeMilestones([]);
    expect(list.length, 6);
    expect(list.where((m) => m.earned), isEmpty);
  });

  test('milestones are earned from the task list', () {
    final tasks = [
      t('1', DateTime(2026, 12, 14), done: true),
      t('2', DateTime(2026, 12, 15), done: true, subject: Subject.physics),
      t('3', DateTime(2026, 12, 16), done: true, subject: Subject.history),
      t('4', DateTime(2026, 12, 17)),
      t('5', DateTime(2026, 12, 18)),
    ];
    final byTitle = {for (final m in computeMilestones(tasks)) m.title: m};
    expect(byTitle['First Step']!.earned, isTrue);
    expect(byTitle['Perfect Day']!.earned, isTrue);
    expect(byTitle['On a Roll']!.earned, isTrue); // 14, 15, 16 all finished
    expect(byTitle['Planner']!.earned, isTrue); // 5 tasks planned
    expect(byTitle['Well Rounded']!.earned, isTrue); // 3 subjects
    expect(byTitle['Task Master']!.earned, isFalse);
    expect(byTitle['Task Master']!.progressText, '3 / 10 tasks');
  });

  test('doneByDay counts only finished tasks per day', () {
    final tasks = [
      t('1', DateTime(2026, 12, 14), done: true),
      t('2', DateTime(2026, 12, 14), done: true),
      t('3', DateTime(2026, 12, 14)),
      t('4', DateTime(2026, 12, 15)),
    ];
    final map = doneByDay(tasks);
    expect(map[DateTime(2026, 12, 14)], 2);
    expect(map.containsKey(DateTime(2026, 12, 15)), isFalse);
  });
}
