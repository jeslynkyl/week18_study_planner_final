import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';

/// Local sign up / log in.

/// HONEST NOTE: this is a school demo. Accounts live only on this device
/// (SharedPreferences) and passwords are stored as salted SHA-256 hashes, so
/// the plain password is never saved. A real product would use a server and
/// a slow password hash (bcrypt / Argon2) instead.

/// Every method that can fail returns an error message (null = success), so
/// screens can show it directly under the form.

class AuthProvider extends ChangeNotifier {
  static const _accountsKey = 'accounts';
  static const _sessionKey = 'session_email';

  /// [prefs] null = keep everything in memory (used by tests).
  // The field is private, so a named parameter cannot be written as
  // `this._prefs`; assigning it in the initializer list is intended.
  // ignore: prefer_initializing_formals
  AuthProvider({SharedPreferences? prefs}) : _prefs = prefs {
    _load();
  }

  final SharedPreferences? _prefs;
  final List<Account> _accounts = [];
  Account? _current;

  Account? get currentUser => _current;
  bool get isLoggedIn => _current != null;

  // ---- storage ---------------------------------------------------------

  void _load() {
    final raw = _prefs?.getString(_accountsKey);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _accounts.addAll(
          list.map((e) => Account.fromJson(e as Map<String, dynamic>)),
        );
      } catch (_) {
        // Corrupted data: start clean instead of crashing the app.
        _accounts.clear();
      }
    }
    // "Remember me": restore the previous session.
    final email = _prefs?.getString(_sessionKey);
    if (email != null) _current = _find(email);
  }

  void _saveAccounts() {
    _prefs?.setString(
      _accountsKey,
      jsonEncode(_accounts.map((a) => a.toJson()).toList()),
    );
  }

  // ---- helpers ---------------------------------------------------------

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  Account? _find(String email) {
    final e = normalizeEmail(email);
    for (final a in _accounts) {
      if (a.email == e) return a;
    }
    return null;
  }

  static String _newSalt() {
    final rnd = Random.secure();
    return base64Url.encode(List<int>.generate(16, (_) => rnd.nextInt(256)));
  }

  static String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  // ---- actions ---------------------------------------------------------

  String? signUp({
    required String name,
    required String email,
    required String password,
  }) {
    if (_find(email) != null) {
      return 'An account with this email already exists.';
    }
    final salt = _newSalt();
    final account = Account(
      name: name.trim(),
      email: normalizeEmail(email),
      salt: salt,
      passwordHash: _hash(password, salt),
    );
    _accounts.add(account);
    _saveAccounts();
    // The new user is NOT logged in automatically: the app returns to the
    // Login page so they sign in with the credentials they just created.
    return null;
  }

  String? logIn({
    required String email,
    required String password,
    required bool remember,
  }) {
    final account = _find(email);
    // One message for both cases so it never reveals which emails exist.
    if (account == null ||
        _hash(password, account.salt) != account.passwordHash) {
      return 'Incorrect email or password.';
    }
    _current = account;
    if (remember) {
      _prefs?.setString(_sessionKey, account.email);
    } else {
      _prefs?.remove(_sessionKey);
    }
    notifyListeners();
    return null;
  }

  void logOut() {
    _current = null;
    _prefs?.remove(_sessionKey);
    notifyListeners();
  }

  /// Offline "forgot password": there is no server to email a link, so the demo lets the user choose a new password on this device.
  String? resetPassword({required String email, required String newPassword}) {
    final account = _find(email);
    if (account == null) return 'No account found with this email.';
    final salt = _newSalt();
    final i = _accounts.indexOf(account);
    _accounts[i] = account.copyWith(
      salt: salt,
      passwordHash: _hash(newPassword, salt),
    );
    _saveAccounts();
    notifyListeners();
    return null;
  }

  // ---- profile ---------------------------------------------------------

  // Swaps in the updated account everywhere it is kept, then saves.
  void _replace(Account updated) {
    final i = _accounts.indexWhere((a) => a.email == updated.email);
    if (i != -1) _accounts[i] = updated;
    _current = updated;
    _saveAccounts();
    notifyListeners();
  }

  /// Saves all editable profile details at once.
  ///
  /// [photoBase64] null keeps the current picture; pass [clearPhoto] to
  /// remove it. Returns an error message, or null on success.
  String? updateProfile({
    required String name,
    String school = '',
    String course = '',
    String? photoBase64,
    bool clearPhoto = false,
  }) {
    final account = _current;
    if (account == null) return 'You are not logged in.';
    final trimmed = name.trim();
    if (trimmed.length < 2) return 'Name is too short.';
    _replace(
      account.copyWith(
        name: trimmed,
        school: school.trim(),
        course: course.trim(),
        photo: photoBase64,
        clearPhoto: clearPhoto,
      ),
    );
    return null;
  }

  /// Changes the display name of the logged-in user.
  String? updateName(String name) {
    final account = _current;
    if (account == null) return 'You are not logged in.';
    final trimmed = name.trim();
    if (trimmed.length < 2) return 'Name is too short.';
    _replace(account.copyWith(name: trimmed));
    return null;
  }

  /// Changes the password after checking the current one.
  String? changePassword({
    required String current,
    required String newPassword,
  }) {
    final account = _current;
    if (account == null) return 'You are not logged in.';
    if (_hash(current, account.salt) != account.passwordHash) {
      return 'Current password is incorrect.';
    }
    final salt = _newSalt();
    _replace(
      account.copyWith(salt: salt, passwordHash: _hash(newPassword, salt)),
    );
    return null;
  }
}
