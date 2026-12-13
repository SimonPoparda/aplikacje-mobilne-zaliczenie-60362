import 'dart:convert';

import 'package:dsw60362/core/constants/auth_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthPreferencesService {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userEmailKey = 'user_email';
  static const String _registeredUsersKey = 'registered_users';
  static const String _legacyRegisteredEmailKey = 'registered_email';
  static const String _legacyRegisteredPasswordKey = 'registered_password';

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  Future<Map<String, String>> _loadRegisteredUsers(
    SharedPreferences prefs,
  ) async {
    final users = <String, String>{};

    final legacyEmail = prefs.getString(_legacyRegisteredEmailKey);
    final legacyPassword = prefs.getString(_legacyRegisteredPasswordKey);
    if (legacyEmail != null &&
        legacyEmail.trim().isNotEmpty &&
        legacyPassword != null) {
      users[normalizeEmail(legacyEmail)] = legacyPassword;
    }

    final rawJson = prefs.getString(_registeredUsersKey);
    if (rawJson != null && rawJson.isNotEmpty) {
      final decoded = jsonDecode(rawJson);
      if (decoded is Map<String, Object?>) {
        for (final entry in decoded.entries) {
          final value = entry.value;
          if (value is String) {
            users[normalizeEmail(entry.key)] = value;
          }
        }
      }
    }

    return users;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  Future<String?> getLoggedInEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  Future<void> setLoggedIn({required bool value, String? email}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, value);
    if (email != null) {
      await prefs.setString(_userEmailKey, email.trim());
    }
  }

  Future<void> registerUser({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _loadRegisteredUsers(prefs);
    users[normalizeEmail(email)] = password;
    await prefs.setString(_registeredUsersKey, jsonEncode(users));
  }

  Future<bool> isKnownEmail(String email) async {
    final normalizedEmail = normalizeEmail(email);
    if (normalizedEmail == normalizeEmail(AuthConstants.defaultEmail)) {
      return true;
    }
    final prefs = await SharedPreferences.getInstance();
    final users = await _loadRegisteredUsers(prefs);
    return users.containsKey(normalizedEmail);
  }

  Future<bool> validateCredentials({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = normalizeEmail(email);
    final prefs = await SharedPreferences.getInstance();
    final users = await _loadRegisteredUsers(prefs);

    final registeredPassword = users[normalizedEmail];
    if (registeredPassword != null) {
      return registeredPassword == password;
    }

    return normalizedEmail == normalizeEmail(AuthConstants.defaultEmail) &&
        password == AuthConstants.defaultPassword;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_userEmailKey);
  }
}
