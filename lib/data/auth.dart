import 'package:shared_preferences/shared_preferences.dart';

// ── Hardcoded PIN ──────────────────────────────────────────────────
// Change this value to update the PIN.

class Auth {
  Auth._();

  static const String _pin = '0911';
  static const String _firstTimeKey = 'first_time_user';
  static const String _sessionKey = 'is_logged_in';

  /// Returns true if the given PIN is valid.
  static bool validatePin(String pin) {
    return pin == _pin;
  }

  /// Call this after completing the envelope (first time only).
  static Future<void> completeFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstTimeKey, false);
  }

  /// Returns true if this is the user's first time (envelope should be shown).
  static Future<bool> isFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_firstTimeKey) ?? true;
  }

  /// Call this after a successful login to persist the session.
  static Future<void> saveSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sessionKey, true);
  }

  /// Returns true if the user has already logged in before (session exists).
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sessionKey) ?? false;
  }

  /// Call this to log out and clear the session.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}