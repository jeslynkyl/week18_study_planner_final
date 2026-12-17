import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week14_static_ui/main.dart';
import 'package:week14_static_ui/models/subject.dart';
import 'package:week14_static_ui/providers/auth_provider.dart';
import 'package:week14_static_ui/providers/task_provider.dart';
import 'package:week14_static_ui/utils/date_helpers.dart';
import 'package:week14_static_ui/widgets/task_card.dart';

void main() {
  group('TaskProvider', () {
    final day = DateTime(2026, 12, 15);

    test('adds a task and counts it', () {
      final store = TaskProvider(withSampleData: false);
      store.addTask(
        title: '  Read chapter 1  ',
        subject: Subject.history,
        date: day,
        time: const TimeOfDay(hour: 9, minute: 0),
      );
      expect(store.totalCount(day), 1);
      expect(store.tasksOn(day).first.title, 'Read chapter 1'); // trimmed
      expect(store.hasTasksOn(day), isTrue);
    });

    test('toggling a task updates the done count', () {
      final store = TaskProvider(withSampleData: false);
      store.addTask(
        title: 'Math review',
        subject: Subject.mathematics,
        date: day,
        time: const TimeOfDay(hour: 9, minute: 0),
      );
      final id = store.tasksOn(day).first.id;
      store.toggleDone(id);
      expect(store.doneCount(day), 1);
      store.toggleDone(id);
      expect(store.doneCount(day), 0);
    });

    test('removing and restoring a task', () {
      final store = TaskProvider(withSampleData: false);
      store.addTask(
        title: 'Physics set',
        subject: Subject.physics,
        date: day,
        time: const TimeOfDay(hour: 13, minute: 0),
      );
      final task = store.tasksOn(day).first;
      store.removeTask(task.id);
      expect(store.totalCount(day), 0);
      store.restoreTask(task);
      expect(store.totalCount(day), 1);
    });

    test('custom subjects can be added and duplicates are detected', () {
      final store = TaskProvider(withSampleData: false);
      final before = store.subjects.length;
      final chem = store.addSubject(
        name: '  Chemistry ',
        colors: SubjectColors.palette.first,
      );
      expect(store.subjects.length, before + 1);
      expect(chem.label, 'Chemistry'); // trimmed
      expect(store.subjectExists('chemistry'), isTrue); // ignores case
      expect(store.subjectExists('Biology'), isFalse);
    });

    test('tasks are sorted by time', () {
      final store = TaskProvider(withSampleData: false);
      store.addTask(
        title: 'Evening task',
        subject: Subject.other,
        date: day,
        time: const TimeOfDay(hour: 20, minute: 0),
      );
      store.addTask(
        title: 'Morning task',
        subject: Subject.other,
        date: day,
        time: const TimeOfDay(hour: 8, minute: 0),
      );
      expect(store.tasksOn(day).map((t) => t.title).toList(), [
        'Morning task',
        'Evening task',
      ]);
    });
  });

  group('App', () {
    testWidgets('shows the empty state when there are no tasks', (
      tester,
    ) async {
      await tester.pumpWidget(const StudyPlannerApp(skipIntro: true, seedSampleData: false));
      await tester.pumpAndSettle();
      expect(find.text('No tasks planned for today.'), findsOneWidget);
    });

    testWidgets('Add Task form shows validation errors when empty', (
      tester,
    ) async {
      await tester.pumpWidget(const StudyPlannerApp(skipIntro: true, seedSampleData: false));
      await tester.pumpAndSettle();

      // Open the form with the "+" button.
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      expect(find.text('New Task'), findsOneWidget);

      // Submit without filling anything in.
      await tester.ensureVisible(find.text('Save Task'));
      await tester.tap(find.text('Save Task'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a task title.'), findsOneWidget);
      expect(find.text('Please choose a subject.'), findsOneWidget);
      expect(find.text('Please pick a time.'), findsOneWidget);
    });

    testWidgets('Home arrows move to the next day and back to today', (
      tester,
    ) async {
      await tester.pumpWidget(const StudyPlannerApp(skipIntro: true));
      await tester.pumpAndSettle();
      expect(find.text('Today'), findsOneWidget);

      // Next day: sample data has one task tomorrow.
      await tester.tap(find.byTooltip('Next day'));
      await tester.pumpAndSettle();
      expect(find.text('Tomorrow'), findsOneWidget);
      expect(find.text('Math - Quiz Reviewer'), findsOneWidget);

      // The "Today" shortcut returns to today's tasks.
      await tester.tap(find.widgetWithText(InkWell, 'Today'));
      await tester.pumpAndSettle();
      expect(find.text('Math - Chapter 5 & 6 Review'), findsOneWidget);
    });

    testWidgets('sample tasks show and ticking one updates progress', (
      tester,
    ) async {
      await tester.pumpWidget(const StudyPlannerApp(skipIntro: true));
      await tester.pumpAndSettle();

      expect(find.text('1 out of 3 done'), findsOneWidget);

      // Tick the first (9:00 AM) task: its checkbox is the GestureDetector
      // inside the first TaskCard.
      final checkbox = find.descendant(
        of: find.byType(TaskCard).first,
        matching: find.byType(GestureDetector),
      );
      await tester.tap(checkbox.first);
      await tester.pumpAndSettle();

      expect(find.text('2 out of 3 done'), findsOneWidget);
    });

    testWidgets('three-dot menu deletes after confirming, UNDO restores',
        (tester) async {
      await tester.pumpWidget(const StudyPlannerApp(skipIntro: true));
      await tester.pumpAndSettle();

      expect(find.text('Math - Chapter 5 & 6 Review'), findsOneWidget);

      await tester.tap(find.byTooltip('Task options').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete task?'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Math - Chapter 5 & 6 Review'), findsNothing);
      expect(find.text('1 out of 2 done'), findsOneWidget);

      await tester.tap(find.text('UNDO'));
      await tester.pumpAndSettle();
      expect(find.text('Math - Chapter 5 & 6 Review'), findsOneWidget);
    });

    testWidgets('bottom nav opens Progress and Profile', (
      tester,
    ) async {
      await tester.pumpWidget(const StudyPlannerApp(skipIntro: true));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Calendar'));
      await tester.pumpAndSettle(); // lets the sliding pill finish
      await tester.tap(find.byTooltip('Progress'));
      await tester.pumpAndSettle();
      expect(find.text('Your Progress'), findsOneWidget);
      expect(find.text('Completion rate'), findsOneWidget);
      expect(find.text('Study Analytics'), findsOneWidget);

      // Next week has no tasks yet.
      await tester.tap(find.byTooltip('Next week'));
      await tester.pumpAndSettle();
      expect(find.text('Next Week'), findsOneWidget);

      await tester.tap(find.byTooltip('Home'));
      await tester.pumpAndSettle();
      expect(find.text("Today's Progress"), findsOneWidget);

      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Study Activity'), findsOneWidget);
      expect(find.text('Milestones'), findsOneWidget);
    });

    testWidgets('Profile: edit sheet saves school and course', (tester) async {
      final auth = AuthProvider()
        ..signUp(name: 'Jeslyn Sesma', email: 'jes@mail.com', password: 'secret1')
        ..logIn(email: 'jes@mail.com', password: 'secret1', remember: false);
      await tester.pumpWidget(StudyPlannerApp(skipIntro: true, auth: auth));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Jeslyn Sesma'), findsOneWidget);
      expect(find.text('JS'), findsOneWidget); // initials, no photo yet

      await tester.tap(find.byTooltip('Edit profile'));
      await tester.pumpAndSettle();
      expect(find.text('School name:'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(1), 'NTC');
      await tester.enterText(find.byType(TextFormField).at(2), 'BSIT');
      final save = find.text('Save Changes');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(find.text('NTC'), findsOneWidget);
      expect(find.text('BSIT'), findsOneWidget);
    });

    testWidgets('Profile: Log Out asks first, then returns to Login', (
      tester,
    ) async {
      await tester.pumpWidget(const StudyPlannerApp(skipIntro: true));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();

      final logOut = find.widgetWithText(OutlinedButton, 'Log Out');
      await tester.ensureVisible(logOut);
      await tester.pumpAndSettle();
      await tester.tap(logOut);
      await tester.pumpAndSettle();
      expect(find.text('Log out?'), findsOneWidget);

      // Cancel keeps us on the profile.
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('My Profile'), findsOneWidget);

      await tester.ensureVisible(logOut);
      await tester.pumpAndSettle();
      await tester.tap(logOut);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Log Out'));
      await tester.pumpAndSettle();
      expect(find.text('Forgot Password ?'), findsOneWidget);
    });

    testWidgets('Calendar tab: new header, month arrows and Go to today', (
      tester,
    ) async {
      await tester.pumpWidget(const StudyPlannerApp(skipIntro: true));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Calendar'));
      await tester.pumpAndSettle();
      expect(find.text('Your Schedule'), findsOneWidget);
      // The Home header (logo + bell) is gone from this tab.
      expect(find.byTooltip('Reminders'), findsNothing);

      final now = DateTime.now();
      final nextMonth = DateTime(now.year, now.month + 1);
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      expect(
        find.text('${monthName(nextMonth.month)} ${nextMonth.year}'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Go to today'));
      await tester.pumpAndSettle();
      expect(find.text('${monthName(now.month)} ${now.year}'), findsOneWidget);
      expect(find.text('Math - Chapter 5 & 6 Review'), findsOneWidget);
    });

    testWidgets('three-dot menu Edit changes the task title', (tester) async {
      await tester.pumpWidget(const StudyPlannerApp(skipIntro: true));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Task options').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Task'), findsOneWidget);
      // The form starts pre-filled with the current title.
      expect(find.text('Math - Chapter 5 & 6 Review'), findsWidgets);

      await tester.enterText(
        find.byType(TextFormField).first,
        'Math - Midterm Review',
      );
      final save = find.text('Save Changes');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(find.text('Math - Midterm Review'), findsOneWidget);
      expect(find.text('Math - Chapter 5 & 6 Review'), findsNothing);
      // Editing must not change the done count.
      expect(find.text('1 out of 3 done'), findsOneWidget);
    });
  });
}
