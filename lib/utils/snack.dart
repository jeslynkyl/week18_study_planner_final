import 'package:material_ui/material_ui.dart';

/// It takes a [ScaffoldMessengerState] (not a BuildContext) so a screen can grab the messenger first, pop itself,
/// and still show the message safely.
void showAppSnack(
  ScaffoldMessengerState messenger,
  String message, {
  SnackBarAction? action,
}) {
  messenger
    // Hide the previous message so messages never queue up.
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        action: action,
        persist: false,
        duration: const Duration(seconds: 4),
      ),
    );
}
