import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class SessionHelper {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserId = 'user_id';
  static const String _keyUserNama = 'user_nama';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserRole = 'user_role';

  /// Save user login session
  static Future<void> saveUserSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    if (user.id != null) {
      await prefs.setInt(_keyUserId, user.id!);
    }
    await prefs.setString(_keyUserNama, user.nama);
    await prefs.setString(_keyUserEmail, user.email);
    await prefs.setString(_keyUserRole, user.role);
  }

  /// Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Get current user role ('admin' or 'user')
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserRole);
  }

  /// Get current user ID
  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserId);
  }

  /// Get current user Name
  static Future<String?> getUserNama() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserNama);
  }

  /// Get current user Email
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  /// Get current full UserModel from session (excluding password)
  static Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    if (!isLoggedIn) return null;

    final id = prefs.getInt(_keyUserId);
    final nama = prefs.getString(_keyUserNama) ?? '';
    final email = prefs.getString(_keyUserEmail) ?? '';
    final role = prefs.getString(_keyUserRole) ?? 'user';

    return UserModel(
      id: id,
      nama: nama,
      email: email,
      password: '',
      role: role,
    );
  }

  /// Clear session (logout)
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
