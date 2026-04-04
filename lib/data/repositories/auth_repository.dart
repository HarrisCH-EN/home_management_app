import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_management_app/data/models/user.dart';

class AuthRepository {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _isLoggedInKey = 'is_logged_in';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get isLoggedIn => _prefs.getBool(_isLoggedInKey) ?? false;

  String? get token => _prefs.getString(_tokenKey);

  User? getCurrentUser() {
    final userJson = _prefs.getString(_userKey);
    if (userJson == null) return null;
    return User.fromJson({
      'user_id': userJson,
      'name': 'Eleanor Vance',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> login(String phone, String code) async {
    final mockToken = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
    await _prefs.setString(_tokenKey, mockToken);
    await _prefs.setString(_userKey, phone);
    await _prefs.setBool(_isLoggedInKey, true);
  }

  Future<void> logout() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
    await _prefs.setBool(_isLoggedInKey, false);
  }

  Future<void> updateUserName(String name) async {
    await _prefs.setString('user_name', name);
  }

  String getUserName() {
    return _prefs.getString('user_name') ?? 'Eleanor Vance';
  }
}
