import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists authentication session status in [SharedPreferences] so app launch
/// routes directly to the authenticated shell or login screen.
class AuthSessionService {
  static const String loggedInKey = '021_trade.auth.logged_in.v1';
  static const String userEmailKey = '021_trade.auth.user_email.v1';

  final SharedPreferences _prefs;
  final ValueNotifier<bool> isLoggedInNotifier;

  AuthSessionService({required SharedPreferences prefs})
      : _prefs = prefs,
        isLoggedInNotifier = ValueNotifier<bool>(
          prefs.getBool(loggedInKey) ?? false,
        );

  bool get isLoggedIn => _prefs.getBool(loggedInKey) ?? false;

  String? get userEmail {
    final raw = _prefs.getString(userEmailKey);
    if (raw == null || raw.trim().isEmpty) return null;
    return raw.trim();
  }

  Future<void> login({String? email}) async {
    await _prefs.setBool(loggedInKey, true);
    final trimmed = email?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      await _prefs.setString(userEmailKey, trimmed);
    }
    isLoggedInNotifier.value = true;
  }

  Future<void> logout() async {
    await _prefs.setBool(loggedInKey, false);
    await _prefs.remove(userEmailKey);
    isLoggedInNotifier.value = false;
  }

  void dispose() {
    isLoggedInNotifier.dispose();
  }
}
