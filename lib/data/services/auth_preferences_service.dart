import 'package:dsw60362/core/constants/auth_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthPreferencesService {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userEmailKey = 'user_email';
  static const String _registeredEmailKey = 'registered_email';
  static const String _registeredPasswordKey = 'registered_password';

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
      await prefs.setString(_userEmailKey, email);
    }
  }

  Future<void> registerUser({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_registeredEmailKey, email.trim());
    await prefs.setString(_registeredPasswordKey, password);
  }

  Future<bool> isKnownEmail(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == AuthConstants.defaultEmail.toLowerCase()) {
      return true;
    }
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_registeredEmailKey)?.toLowerCase();
    return savedEmail != null && normalizedEmail == savedEmail;
  }

  Future<bool> validateCredentials({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == AuthConstants.defaultEmail.toLowerCase() &&
        password == AuthConstants.defaultPassword) {
      return true;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_registeredEmailKey)?.toLowerCase();
    final savedPassword = prefs.getString(_registeredPasswordKey);

    return savedEmail != null &&
        savedPassword != null &&
        normalizedEmail == savedEmail &&
        password == savedPassword;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_userEmailKey);
  }
}
