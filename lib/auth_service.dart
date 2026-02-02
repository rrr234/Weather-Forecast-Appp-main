import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';

  static String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  static Future<bool> register(String username, String password) async {
    if (username.isEmpty || password.isEmpty) return false;
    if (username.length < 3) return false;
    if (password.length < 6) return false;

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey) ?? '{}';
    final users = jsonDecode(usersJson) as Map<String, dynamic>;

    if (users.containsKey(username)) return false;

    users[username] = {
      'password_hash': _hashPassword(password),
      'created_at': DateTime.now().toIso8601String(),
      'saved_passwords': [],
    };

    await prefs.setString(_usersKey, jsonEncode(users));
    return true;
  }

  static Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey) ?? '{}';
    final users = jsonDecode(usersJson) as Map<String, dynamic>;

    if (!users.containsKey(username)) return false;

    final user = users[username] as Map<String, dynamic>;
    final storedHash = user['password_hash'] as String;
    final providedHash = _hashPassword(password);

    if (storedHash == providedHash) {
      await prefs.setString(_currentUserKey, username);
      return true;
    }
    return false;
  }

  static Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  static Future<List<String>> getSavedPasswords(String username) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey) ?? '{}';
    final users = jsonDecode(usersJson) as Map<String, dynamic>;

    if (!users.containsKey(username)) return [];

    final user = users[username] as Map<String, dynamic>;
    final passwords = user['saved_passwords'] as List<dynamic>;
    return passwords.cast<String>();
  }

  static Future<void> savePassword(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey) ?? '{}';
    final users = jsonDecode(usersJson) as Map<String, dynamic>;

    if (!users.containsKey(username)) return;

    final user = users[username] as Map<String, dynamic>;
    final passwords = user['saved_passwords'] as List<dynamic>;

    if (!passwords.contains(password)) {
      passwords.insert(0, password);
      if (passwords.length > 50) passwords.removeLast();
      await prefs.setString(_usersKey, jsonEncode(users));
    }
  }

  static Future<void> deletePassword(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey) ?? '{}';
    final users = jsonDecode(usersJson) as Map<String, dynamic>;

    if (!users.containsKey(username)) return;

    final user = users[username] as Map<String, dynamic>;
    final passwords = user['saved_passwords'] as List<dynamic>;

    passwords.removeWhere((p) => p == password);
    await prefs.setString(_usersKey, jsonEncode(users));
  }
}
