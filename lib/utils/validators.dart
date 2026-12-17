/// Small form validators shared by the Login and Sign Up screens.
/// Each returns an error message, or null when the value is fine.
String? validateEmail(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Please enter your email.';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
  return ok ? null : 'Please enter a valid email address.';
}

// Returns an error message, or null when valid: the format Flutter's validator expects.
String? validatePassword(String? value) {
  final text = value ?? '';
  if (text.isEmpty) return 'Please enter your password.';
  if (text.length < 6) return 'Password must be at least 6 characters.';
  return null;
}
