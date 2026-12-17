import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/auth_provider.dart';
import 'providers/task_provider.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Needed before using plugins (SharedPreferences) ahead of runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // seedSampleData: false = a new account starts with an empty planner.
  // (Tests keep the example tasks so they have something to tick)
  runApp(StudyPlannerApp(prefs: prefs, seedSampleData: false));
}

class StudyPlannerApp extends StatelessWidget {
  /// Tests pass false to start with an empty planner.
  final bool seedSampleData;

  /// Tests pass true to open the planner directly, without splash/login.
  final bool skipIntro;

  /// Where accounts are saved. null = memory only (tests).
  final SharedPreferences? prefs;

  /// Tests can hand in an already logged-in AuthProvider.
  final AuthProvider? auth;

  const StudyPlannerApp({
    super.key,
    this.seedSampleData = true,
    this.skipIntro = false,
    this.prefs,
    this.auth,
  });

  @override
  Widget build(BuildContext context) {
    // Providers sit ABOVE MaterialApp so every screen, including screens opened with Navigator.push, can reach the same data.
    return MultiProvider(
      providers: [
        if (auth != null)
          ChangeNotifierProvider<AuthProvider>.value(value: auth!)
        else
          ChangeNotifierProvider(create: (_) => AuthProvider(prefs: prefs)),
        // Created after AuthProvider so it can follow who is logged in and save each account's tasks separately.
        ChangeNotifierProvider(
          create: (context) => TaskProvider(
            withSampleData: seedSampleData,
            prefs: prefs,
            auth: context.read<AuthProvider>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Study Planner',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // Flow: Splash -> Welcome -> Login / Sign Up -> app. Each screen replaces the previous one with Navigator.pushReplacement.
        home: skipIntro ? const MainShell() : const SplashScreen(),
      ),
    );
  }
}
