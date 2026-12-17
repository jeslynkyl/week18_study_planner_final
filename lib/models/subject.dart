import 'dart:ui' show Color;

import '../theme/app_theme.dart';

class SubjectColors {
  final Color color;
  final Color textColor;
  const SubjectColors(this.color, this.textColor);

  /// Colors the user can pick from when creating a new subject. Each pair was chosen so the dark text stays readable on its light background.
  static const palette = [
    SubjectColors(Color(0xFFB39DDB), Color(0xFF4527A0)), // purple
    SubjectColors(Color(0xFFFFB74D), Color(0xFF8D4E00)), // orange
    SubjectColors(Color(0xFFF48FB1), Color(0xFF880E4F)), // pink
    SubjectColors(Color(0xFF80CBC4), Color(0xFF00574B)), // teal
    SubjectColors(Color(0xFF90A4AE), Color(0xFF263238)), // slate
    SubjectColors(Color(0xFFFFF176), Color(0xFF7A6A00)), // yellow
    SubjectColors(Color(0xFF81D4FA), Color(0xFF01579B)), // sky blue
    SubjectColors(Color(0xFFA5D6A7), Color(0xFF1B5E20)), // green
    SubjectColors(Color(0xFFEF9A9A), Color(0xFFB71C1C)), // red
    SubjectColors(Color(0xFFBCAAA4), Color(0xFF3E2723)), // brown
    SubjectColors(Color(0xFFC5E1A5), Color(0xFF33691E)), // lime
    SubjectColors(Color(0xFF9FA8DA), Color(0xFF1A237E)), // indigo
  ];
}

class Subject {
  final String id;
  final String label;
  final Color color;
  final Color textColor;

  const Subject({
    required this.id,
    required this.label,
    required this.color,
    required this.textColor,
  });

  // Built-in subjects every user starts with.
  static const mathematics = Subject(
    id: 'mathematics',
    label: 'Mathematics',
    color: AppColors.tagMath,
    textColor: AppColors.tagMathText,
  );
  static const physics = Subject(
    id: 'physics',
    label: 'Physics',
    color: AppColors.tagPhysics,
    textColor: AppColors.tagPhysicsText,
  );
  static const history = Subject(
    id: 'history',
    label: 'History',
    color: AppColors.tagHistory,
    textColor: AppColors.tagHistoryText,
  );
  static const other = Subject(
    id: 'other',
    label: 'Other',
    color: AppColors.tagOther,
    textColor: AppColors.tagOtherText,
  );

  static const defaults = [mathematics, physics, history, other];

  @override
  bool operator ==(Object other) => other is Subject && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
