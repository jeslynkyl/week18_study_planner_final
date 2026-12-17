import 'package:material_ui/material_ui.dart';

import 'subject.dart';

class Task {
  final String id;
  final String title;
  final Subject subject;

  /// Date only (time part is always midnight).
  final DateTime date;
  final TimeOfDay time;
  final bool done;

  const Task({
    required this.id,
    required this.title,
    required this.subject,
    required this.date,
    required this.time,
    this.done = false,
  });

  /// Used to sort a day's tasks from earliest to latest.
  int get minutesOfDay => time.hour * 60 + time.minute;

  Task copyWith({bool? done}) => Task(
    id: id,
    title: title,
    subject: subject,
    date: date,
    time: time,
    done: done ?? this.done,
  );
}
