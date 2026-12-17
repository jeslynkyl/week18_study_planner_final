import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/subject.dart';
import '../models/task.dart';
import '../utils/date_helpers.dart';
import 'auth_provider.dart';

class TaskProvider extends ChangeNotifier {
  /// [prefs] null = memory only (tests). [auth] lets the provider follow who
  /// is logged in so each account loads and saves its own tasks.
  TaskProvider({
    bool withSampleData = true,
    SharedPreferences? prefs,
    AuthProvider? auth,
  }) : _seed = withSampleData,
       // Private fields cannot be named parameters (`this._prefs`), so assigning them here is intended.
       // ignore: prefer_initializing_formals
       _prefs = prefs,
       // ignore: prefer_initializing_formals
       _auth = auth {
    _owner = auth?.currentUser?.email;
    auth?.addListener(_onAuthChanged);
    _load();
  }

  final bool _seed;
  final SharedPreferences? _prefs;
  final AuthProvider? _auth;
  String? _owner; // email of the account whose tasks are loaded
  bool _loading = false; // true while loading, so we do not save half-way

  final List<Task> _tasks = [];
  // Starts with the built-in subjects; the user can add more at runtime.
  final List<Subject> _subjects = List.of(Subject.defaults);
  DateTime _selectedDate = dateOnly(DateTime.now());
  int _nextId = 0;
  int _nextSubjectId = 0;

  @override
  void dispose() {
    _auth?.removeListener(_onAuthChanged);
    super.dispose();
  }

  // ---- saving and loading ----------------------------------------------

  String get _key => 'tasks_$_owner';

  void _onAuthChanged() {
    final email = _auth?.currentUser?.email;
    if (email == _owner) return;
    _owner = email;
    if (email == null) return;
    _load();
    notifyListeners();
  }

  /// Writes the current tasks and custom subjects to the device.
  void _save() {
    if (_loading || _prefs == null || _owner == null) return;
    final custom = _subjects.where((s) => !_isBuiltIn(s)).toList();
    _prefs.setString(
      _key,
      jsonEncode({
        'nextId': _nextId,
        'nextSubjectId': _nextSubjectId,
        'subjects': [
          for (final s in custom)
            {
              'id': s.id,
              'label': s.label,
              'color': s.color.toARGB32(),
              'textColor': s.textColor.toARGB32(),
            },
        ],
        'tasks': [
          for (final t in _tasks)
            {
              'id': t.id,
              'title': t.title,
              'subject': t.subject.id,
              'date': t.date.toIso8601String(),
              'hour': t.time.hour,
              'minute': t.time.minute,
              'done': t.done,
            },
        ],
      }),
    );
  }

  bool _isBuiltIn(Subject s) => Subject.defaults.any((d) => d.id == s.id);

  /// Replaces what is in memory with the saved data of [_owner].
  void _load() {
    _loading = true;
    _tasks.clear();
    _subjects
      ..clear()
      ..addAll(Subject.defaults);
    _nextId = 0;
    _nextSubjectId = 0;

    final raw = (_prefs != null && _owner != null)
        ? _prefs.getString(_key)
        : null;
    if (raw != null) {
      try {
        _readJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Damaged data: start with an empty list instead of crashing.
        _tasks.clear();
      }
    } else if (_seed && (_prefs == null || _owner != null)) {
      // First time for this account (or a test): show example tasks so the
      // app does not look empty. They are saved like any other task.
      _loadSampleData();
    }
    _loading = false;
    _save();
  }

  void _readJson(Map<String, dynamic> json) {
    _nextId = json['nextId'] as int? ?? 0;
    _nextSubjectId = json['nextSubjectId'] as int? ?? 0;
    for (final s in json['subjects'] as List<dynamic>? ?? const []) {
      final m = s as Map<String, dynamic>;
      _subjects.add(
        Subject(
          id: m['id'] as String,
          label: m['label'] as String,
          color: Color(m['color'] as int),
          textColor: Color(m['textColor'] as int),
        ),
      );
    }
    for (final t in json['tasks'] as List<dynamic>? ?? const []) {
      final m = t as Map<String, dynamic>;
      final subjectId = m['subject'] as String;
      _tasks.add(
        Task(
          id: m['id'] as String,
          title: m['title'] as String,
          // If a subject was lost, fall back to "Other" rather than crash.
          subject: _subjects.firstWhere(
            (s) => s.id == subjectId,
            orElse: () => Subject.other,
          ),
          date: dateOnly(DateTime.parse(m['date'] as String)),
          time: TimeOfDay(hour: m['hour'] as int, minute: m['minute'] as int),
          done: m['done'] as bool? ?? false,
        ),
      );
    }
  }

  /// All subjects, built-in and custom, in the order they were added.
  List<Subject> get subjects => List.unmodifiable(_subjects);

  /// True if a subject with this name exists (ignores case and spaces),
  /// used to stop duplicates like "physics" vs "Physics".
  bool subjectExists(String name) {
    final wanted = name.trim().toLowerCase();
    return _subjects.any((s) => s.label.toLowerCase() == wanted);
  }

  /// Creates a custom subject and returns it so the caller can select it.
  Subject addSubject({required String name, required SubjectColors colors}) {
    final subject = Subject(
      id: 'custom_${_nextSubjectId++}',
      label: name.trim(),
      color: colors.color,
      textColor: colors.textColor,
    );
    _subjects.add(subject);
    _save();
    // Rebuilds every widget watching subjects (the Add Task sheet).
    notifyListeners();
    return subject;
  }

  /// The day currently chosen in the Calendar screen.
  DateTime get selectedDate => _selectedDate;

  /// Read-only copy of every task (the Progress screen needs all of them).
  List<Task> get allTasks => List.unmodifiable(_tasks);

  /// Tasks on [day], sorted by time.
  List<Task> tasksOn(DateTime day) {
    final list = _tasks.where((t) => isSameDay(t.date, day)).toList()
      ..sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));
    return list;
  }

  int totalCount(DateTime day) =>
      _tasks.where((t) => isSameDay(t.date, day)).length;

  int doneCount(DateTime day) =>
      _tasks.where((t) => isSameDay(t.date, day) && t.done).length;

  /// Used by the calendar to draw a small dot under days that have tasks.
  bool hasTasksOn(DateTime day) => _tasks.any((t) => isSameDay(t.date, day));

  /// Changes the selected calendar day and tells listeners to rebuild.
  void selectDate(DateTime day) {
    _selectedDate = dateOnly(day);
    notifyListeners();
  }

  /// Adds a task
  void addTask({
    required String title,
    required Subject subject,
    required DateTime date,
    required TimeOfDay time,
  }) {
    _tasks.add(
      Task(
        id: '${_nextId++}',
        title: title.trim(),
        subject: subject,
        date: dateOnly(date),
        time: time,
      ),
    );
    _save();
    notifyListeners();
  }

  /// Flips a task between done and not done (checkbox tap).
  void toggleDone(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return; // Task was already deleted; nothing to do.
    _tasks[index] = _tasks[index].copyWith(done: !_tasks[index].done);
    _save(); // remembers the tick after the app is closed
    notifyListeners();
  }

  /// Edits an existing task. Keeps its id and its done/not-done state.
  void updateTask({
    required String id,
    required String title,
    required Subject subject,
    required DateTime date,
    required TimeOfDay time,
  }) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _tasks[i] = Task(
      id: id,
      title: title.trim(),
      subject: subject,
      date: dateOnly(date),
      time: time,
      done: _tasks[i].done,
    );
    _save();
    notifyListeners();
  }

  void removeTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _save();
    notifyListeners();
  }

  void restoreTask(Task task) {
    _tasks.add(task);
    _save();
    notifyListeners();
  }

  // Sample data relative to today, so the demo never looks outdated.
  void _loadSampleData() {
    final today = dateOnly(DateTime.now());
    addTask(
      title: 'Math - Chapter 5 & 6 Review',
      subject: Subject.mathematics,
      date: today,
      time: const TimeOfDay(hour: 9, minute: 0),
    );
    addTask(
      title: 'Physics - Pages 10-11 Problem Set',
      subject: Subject.physics,
      date: today,
      time: const TimeOfDay(hour: 13, minute: 0),
    );
    addTask(
      title: 'Reading - Life and Works of Rizal',
      subject: Subject.history,
      date: today,
      time: const TimeOfDay(hour: 20, minute: 30),
    );
    // Mark the last one done so the progress bar starts partly filled.
    toggleDone(_tasks.last.id);
    addTask(
      title: 'Math - Quiz Reviewer',
      subject: Subject.mathematics,
      date: today.add(const Duration(days: 1)),
      time: const TimeOfDay(hour: 10, minute: 0),
    );
    addTask(
      title: 'Physics - Lab Report',
      subject: Subject.physics,
      date: today.add(const Duration(days: 3)),
      time: const TimeOfDay(hour: 14, minute: 0),
    );
  }
}
