import '../models/subject.dart';
import '../models/task.dart';
import 'date_helpers.dart';

// Pure calculations for the Progress screen. Nothing here touches Flutter widgets, so every rule can be unit-tested on its own.

/// Monday of the week that contains [d].
DateTime startOfWeek(DateTime d) {
  final day = dateOnly(d);
  // DateTime.weekday: Monday = 1 ... Sunday = 7.
  return DateTime(day.year, day.month, day.day - (day.weekday - 1));
}

DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

class DayStat {
  final DateTime date;
  final int total;
  final int done;
  const DayStat(this.date, this.total, this.done);

  /// 0.0 - 1.0. A day with no tasks counts as 0 (nothing to show).
  double get rate => total == 0 ? 0 : done / total;
}

class SubjectStat {
  final Subject subject;
  final int total;
  final int done;
  const SubjectStat(this.subject, this.total, this.done);

  double get rate => total == 0 ? 0 : done / total;
}

/// Everything the Progress screen shows for one Monday-Sunday week.
class WeekStats {
  final DateTime start;
  final List<DayStat> days;
  final List<SubjectStat> subjects;
  final int total;
  final int done;

  const WeekStats({
    required this.start,
    required this.days,
    required this.subjects,
    required this.total,
    required this.done,
  });

  double get rate => total == 0 ? 0 : done / total;
  DateTime get end => addDays(start, 6);
}

WeekStats weekStats(List<Task> tasks, DateTime weekStart) {
  final start = startOfWeek(weekStart);
  final days = <DayStat>[];
  final bySubject = <String, List<int>>{}; // id -> [total, done]
  final subjectById = <String, Subject>{};
  var total = 0;
  var done = 0;

  for (var i = 0; i < 7; i++) {
    final day = addDays(start, i);
    final onDay = tasks.where((t) => isSameDay(t.date, day)).toList();
    final d = onDay.where((t) => t.done).length;
    days.add(DayStat(day, onDay.length, d));
    total += onDay.length;
    done += d;
    for (final t in onDay) {
      subjectById[t.subject.id] = t.subject;
      final counts = bySubject.putIfAbsent(t.subject.id, () => [0, 0]);
      counts[0]++;
      if (t.done) counts[1]++;
    }
  }

  final subjects = [
    for (final e in bySubject.entries)
      SubjectStat(subjectById[e.key]!, e.value[0], e.value[1]),
  ]..sort((a, b) => b.total.compareTo(a.total)); // busiest subject first

  return WeekStats(
    start: start,
    days: days,
    subjects: subjects,
    total: total,
    done: done,
  );
}

/// Days where there was at least one task and all of them are done.
Set<DateTime> perfectDays(List<Task> tasks) {
  final totals = <DateTime, int>{};
  final dones = <DateTime, int>{};
  for (final t in tasks) {
    final d = dateOnly(t.date);
    totals[d] = (totals[d] ?? 0) + 1;
    if (t.done) dones[d] = (dones[d] ?? 0) + 1;
  }
  return {
    for (final e in totals.entries)
      if (dones[e.key] == e.value) e.key,
  };
}

/// Consecutive perfect days up to today. If today is not finished yet the streak is still alive: counting simply starts from yesterday.
int currentStreak(List<Task> tasks, DateTime today) {
  final perfect = perfectDays(tasks);
  var d = dateOnly(today);
  if (!perfect.contains(d)) d = addDays(d, -1);
  var count = 0;
  while (perfect.contains(d)) {
    count++;
    d = addDays(d, -1);
  }
  return count;
}

/// The longest run of consecutive perfect days ever.
int longestStreak(List<Task> tasks) {
  final days = perfectDays(tasks).toList()..sort();
  var best = 0;
  var run = 0;
  DateTime? previous;
  for (final d in days) {
    run = (previous != null && isSameDay(addDays(previous, 1), d))
        ? run + 1
        : 1;
    if (run > best) best = run;
    previous = d;
  }
  return best;
}

/// Tasks from before today that are still not done.
int overdueCount(List<Task> tasks, DateTime today) {
  final t = dateOnly(today);
  return tasks.where((x) => !x.done && dateOnly(x.date).isBefore(t)).length;
}

/// How many tasks were finished on each day (days with none are missing).
Map<DateTime, int> doneByDay(List<Task> tasks) {
  final map = <DateTime, int>{};
  for (final t in tasks) {
    if (!t.done) continue;
    final d = dateOnly(t.date);
    map[d] = (map[d] ?? 0) + 1;
  }
  return map;
}
