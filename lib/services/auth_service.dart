import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _currentUserKey = 'currentUser';

  // Register user
  Future<bool> register(
      String username, String password, String confirmPassword) async {
    if (username.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      return false;
    }

    if (password != confirmPassword) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();

    // Cek jika username sudah ada
    final existingPassword = prefs.getString('user_$username');
    if (existingPassword != null) {
      return false; 
    }

    // simpan username dan password
    await prefs.setString('user_$username', password);
    return true;
  }

  // Login user
  Future<bool> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();

    // Cek jika username dan password cocok
    final savedPassword = prefs.getString('user_$username');
    if (savedPassword == null || savedPassword != password) {
      return false;
    }

    // Save login session
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_currentUserKey, username);
    return true;
  }

  // Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_currentUserKey);
  }

  // Cek apakah user sudah login
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  // dapatkan username saat ini
  Future<String?> getCurrentUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }
}