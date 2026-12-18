import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _loginKey = 'isLoggedIn';
  static const String _nameKey = 'userName';
  static const String _emailKey = 'userEmail';
  static const String _passwordKey = 'userPassword';

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (name.trim().isEmpty ||
        email.trim().isEmpty ||
        password.length < 6 ||
        !email.contains('@')) {
      return false;
    }

    await prefs.setString(_nameKey, name.trim());
    await prefs.setString(_emailKey, email.trim());
    await prefs.setString(_passwordKey, password);

    return true;
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    const demoEmail = 'demo@mytask.com';
    const demoPassword = '123456';

    final savedEmail = prefs.getString(_emailKey);
    final savedPassword = prefs.getString(_passwordKey);

    bool validLogin = false;

    if (email.trim() == demoEmail &&
        password == demoPassword) {
      validLogin = true;

      if (prefs.getString(_nameKey) == null) {
        await prefs.setString(_nameKey, 'Mahasiswa');
      }

      await prefs.setString(_emailKey, demoEmail);
    } else if (email.trim() == savedEmail &&
        password == savedPassword) {
      validLogin = true;
    }

    if (validLogin) {
      await prefs.setBool(_loginKey, true);
    }

    return validLogin;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loginKey) ?? false;
  }

  Future<String> getName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_nameKey) ?? 'Mahasiswa';
  }

  Future<String> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey) ?? 'demo@mytask.com';
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loginKey, false);
  }
}
