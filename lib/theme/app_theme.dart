import 'package:material_ui/material_ui.dart';

// Every color used by the app lives here so the look stays consistent and
// can be changed in one place (Week 17 polish: no hard-coded colors in screens).
class AppColors {
  static const forest = Color(0xFF2B4A30);
  static const titleGreen = Color(0xFF2F5A3A);
  static const background = Color(0xFFA9BC85);
  static const progressCard = Color(0xFFDADADA);
  static const progressTrack = Color(0xFFB0B0B0);
  static const progressFill = Color(0xFF4F6F55);
  static const taskCard = Color(0xFFD9D8D0);
  static const checkbox = Color(0xFFB4BDB0);
  static const navBar = Color(0xFFDADADA);
  static const calendarSelected = Color(0xFFC3BA7B);
  static const tagMath = Color(0xFFC9D86B);
  static const tagMathText = Color(0xFF6B7A1F);
  static const tagPhysics = Color(0xFF5B8FD0);
  static const tagPhysicsText = Color(0xFF1F4E8C);
  static const tagHistory = Color(0xFFD86B6B);
  static const tagHistoryText = Color(0xFF8C1F1F);
  static const tagOther = Color(0xFFCBB38A);
  static const tagOtherText = Color(0xFF6B4F1F);
  static const danger = Color(0xFFB3413A);
}

// Shared ThemeData: widgets inherit these styles instead of repeating them.
class AppTheme {
  // One ThemeData shared by every screen through MaterialApp(theme: ...).
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      primary: AppColors.forest,
    ),
    scaffoldBackgroundColor: AppColors.background,
    // fontFamily: 'Inter'
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.titleGreen,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.titleGreen,
      ),
      bodyMedium: TextStyle(fontSize: 14, color: Colors.black87),
      bodySmall: TextStyle(fontSize: 12, color: AppColors.titleGreen),
    ),
  );
}
