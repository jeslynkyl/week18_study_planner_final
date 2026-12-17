import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week14_static_ui/models/subject.dart';
import 'package:week14_static_ui/providers/auth_provider.dart';
import 'package:week14_static_ui/providers/task_provider.dart';
import 'package:week14_static_ui/utils/date_helpers.dart';

/// Tasks must survive closing the app: a new TaskProvider created over the
/// same SharedPreferences (= the app opened again) sees the same data.
void main() {
  late SharedPreferences prefs;
  late AuthProvider auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    auth = AuthProvider(prefs: prefs);
    auth.signUp(name: 'Jes', email: 'jes@mail.com', password: 'secret1');
    auth.signUp(name: 'Ana', email: 'ana@mail.com', password: 'secret2');
  });

  TaskProvider open() =>
      TaskProvider(withSampleData: true, prefs: prefs, auth: auth);

  test('ticked tasks are still ticked after the app is reopened', () {
    auth.logIn(email: 'jes@mail.com', password: 'secret1', remember: true);
    final first = open();
    final today = dateOnly(DateTime.now());
    expect(first.doneCount(today), 1); // sample data starts with 1 done

    final undone = first.tasksOn(today).firstWhere((t) => !t.done);
    first.toggleDone(undone.id);
    expect(first.doneCount(today), 2);

    final reopened = open(); // "close and reopen the app"
    expect(reopened.doneCount(today), 2);
    expect(reopened.totalCount(today), 3);
  });

  test('added, edited and deleted tasks and custom subjects are saved', () {
    auth.logIn(email: 'jes@mail.com', password: 'secret1', remember: true);
    final first = open();
    final subject = first.addSubject(
      name: 'Chemistry',
      colors: SubjectColors.palette.first,
    );
    first.addTask(
      title: 'Lab prep',
      subject: subject,
      date: DateTime(2030, 1, 5),
      time: const TimeOfDay(hour: 7, minute: 30),
    );
    final sample = first.tasksOn(dateOnly(DateTime.now())).first;
    first.removeTask(sample.id);

    final reopened = open();
    expect(reopened.subjectExists('Chemistry'), isTrue);
    final lab = reopened.tasksOn(DateTime(2030, 1, 5)).single;
    expect(lab.title, 'Lab prep');
    expect(lab.subject.label, 'Chemistry');
    expect(lab.time, const TimeOfDay(hour: 7, minute: 30));
    expect(
      reopened.allTasks.any((t) => t.id == sample.id),
      isFalse,
    ); // the deleted one stays deleted
  });

  test('each account keeps its own tasks', () {
    auth.logIn(email: 'jes@mail.com', password: 'secret1', remember: false);
    final store = open();
    store.addTask(
      title: 'Only Jes',
      subject: Subject.other,
      date: DateTime(2030, 2, 2),
      time: const TimeOfDay(hour: 9, minute: 0),
    );

    auth.logOut();
    auth.logIn(email: 'ana@mail.com', password: 'secret2', remember: false);
    // The same provider follows the login change and loads Ana's tasks.
    expect(store.hasTasksOn(DateTime(2030, 2, 2)), isFalse);

    auth.logOut();
    auth.logIn(email: 'jes@mail.com', password: 'secret1', remember: false);
    expect(store.hasTasksOn(DateTime(2030, 2, 2)), isTrue);
  });

  test('a logged-out app starts empty and does not save anything', () {
    final store = open();
    expect(store.allTasks, isEmpty);
    expect(prefs.getKeys().any((k) => k.startsWith('tasks_')), isFalse);
  });
}
