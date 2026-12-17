import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week14_static_ui/main.dart';
import 'package:week14_static_ui/providers/auth_provider.dart';

void main() {
  group('AuthProvider', () {
    test('sign up does NOT log in; duplicate emails are rejected', () {
      final auth = AuthProvider();
      expect(
        auth.signUp(name: ' Jeslyn ', email: 'Jes@Mail.com', password: 'secret1'),
        isNull,
      );
      // The user must log in afterwards with the new credentials.
      expect(auth.isLoggedIn, isFalse);
      expect(
        auth.logIn(email: 'jes@mail.com', password: 'secret1', remember: false),
        isNull,
      );
      expect(auth.isLoggedIn, isTrue);
      expect(auth.currentUser!.name, 'Jeslyn'); // trimmed
      expect(auth.currentUser!.email, 'jes@mail.com'); // lower-case
      // The plain password is never stored.
      expect(auth.currentUser!.passwordHash, isNot('secret1'));

      expect(
        auth.signUp(name: 'Other', email: 'jes@mail.com', password: 'secret2'),
        isNotNull,
      );
    });

    test('log in accepts the right password and rejects the wrong one', () {
      final auth = AuthProvider();
      auth.signUp(name: 'Jes', email: 'jes@mail.com', password: 'secret1');
      expect(auth.isLoggedIn, isFalse);

      expect(
        auth.logIn(email: 'jes@mail.com', password: 'wrong', remember: false),
        'Incorrect email or password.',
      );
      expect(auth.isLoggedIn, isFalse);

      expect(
        auth.logIn(email: ' JES@mail.com ', password: 'secret1', remember: false),
        isNull,
      );
      expect(auth.isLoggedIn, isTrue);
    });

    test('reset password replaces the old password', () {
      final auth = AuthProvider();
      auth.signUp(name: 'Jes', email: 'jes@mail.com', password: 'secret1');
      auth.logOut();

      expect(
        auth.resetPassword(email: 'nobody@mail.com', newPassword: 'abcdef'),
        isNotNull,
      );
      expect(auth.resetPassword(email: 'jes@mail.com', newPassword: 'abcdef'), isNull);
      expect(
        auth.logIn(email: 'jes@mail.com', password: 'secret1', remember: false),
        isNotNull,
      );
      expect(
        auth.logIn(email: 'jes@mail.com', password: 'abcdef', remember: false),
        isNull,
      );
    });
  });

  group('profile changes', () {
    test('updateProfile saves school, course and photo', () {
      final auth = AuthProvider();
      auth.signUp(name: 'Jes', email: 'jes@mail.com', password: 'secret1');
      auth.logIn(email: 'jes@mail.com', password: 'secret1', remember: false);
      expect(auth.currentUser!.school, '');

      const photo = 'AQID'; // base64 of the bytes 1, 2, 3
      expect(
        auth.updateProfile(
          name: 'Jeslyn',
          school: ' National Teachers College ',
          course: 'BSIT',
          photoBase64: photo,
        ),
        isNull,
      );
      expect(auth.currentUser!.school, 'National Teachers College');
      expect(auth.currentUser!.course, 'BSIT');
      expect(auth.currentUser!.photoBytes, [1, 2, 3]);

      // photoBase64 null = keep the picture; clearPhoto removes it.
      auth.updateProfile(name: 'Jeslyn', school: 'NTC', course: 'BSIT');
      expect(auth.currentUser!.photoBytes, [1, 2, 3]);
      auth.updateProfile(
        name: 'Jeslyn',
        school: 'NTC',
        course: 'BSIT',
        clearPhoto: true,
      );
      expect(auth.currentUser!.photoBytes, isNull);
    });

    test('updateName changes the logged-in user name', () {
      final auth = AuthProvider();
      auth.signUp(name: 'Jes', email: 'jes@mail.com', password: 'secret1');
      expect(auth.updateName('x'), isNotNull); // too short
      auth.logIn(email: 'jes@mail.com', password: 'secret1', remember: false);
      expect(auth.updateName('  Jeslyn Sesma '), isNull);
      expect(auth.currentUser!.name, 'Jeslyn Sesma');
    });

    test('changePassword needs the correct current password', () {
      final auth = AuthProvider();
      auth.signUp(name: 'Jes', email: 'jes@mail.com', password: 'secret1');
      auth.logIn(email: 'jes@mail.com', password: 'secret1', remember: false);
      expect(
        auth.changePassword(current: 'wrong', newPassword: 'newpass1'),
        'Current password is incorrect.',
      );
      expect(
        auth.changePassword(current: 'secret1', newPassword: 'newpass1'),
        isNull,
      );
      auth.logOut();
      expect(
        auth.logIn(email: 'jes@mail.com', password: 'secret1', remember: false),
        isNotNull,
      );
      expect(
        auth.logIn(email: 'jes@mail.com', password: 'newpass1', remember: false),
        isNull,
      );
    });
  });

  testWidgets('splash -> welcome -> login -> sign up -> login -> planner', (
    tester,
  ) async {
    await tester.pumpWidget(const StudyPlannerApp());
    expect(find.text('STUDY PLANNER'), findsOneWidget);

    // Wait out the splash timer, then the fade to the welcome screen.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot Password ?'), findsOneWidget);

    // Logging in with an unknown account shows the error.
    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    // The button shows a spinner for a moment before the result.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect email or password.'), findsOneWidget);

    // Go to Sign Up and try to submit an empty form first.
    final signUpLink = find.text('Sign up');
    await tester.ensureVisible(signUpLink);
    await tester.tap(signUpLink);
    await tester.pumpAndSettle();
    final create = find.text('Create Account');
    await tester.ensureVisible(create);
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(find.text('Please enter your name.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Jeslyn Sesma');
    await tester.enterText(find.byType(TextFormField).at(1), 'jes@mail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret1');
    await tester.enterText(find.byType(TextFormField).at(3), 'secret1');
    await tester.ensureVisible(create);
    await tester.tap(create);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    // Back on the Login page, NOT inside the planner yet.
    expect(find.text('Account created! Please log in.'), findsOneWidget);
    expect(find.text("Today's Progress"), findsNothing);
    expect(find.text('jes@mail.com'), findsOneWidget); // email pre-filled

    // Log in with the new credentials.
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    // We are inside the app now.
    expect(find.text("Today's Progress"), findsOneWidget);
  });
}
