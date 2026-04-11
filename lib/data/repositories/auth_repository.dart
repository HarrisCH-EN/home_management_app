import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_management_app/data/models/user.dart';

class AuthRepository {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _currentUserIdKey = 'current_user_id';
  static const String _familyIdKey = 'family_data';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get isLoggedIn => _prefs.getBool(_isLoggedInKey) ?? false;

  String? get token => _prefs.getString(_tokenKey);

  User? getCurrentUser() {
    final userJson = _prefs.getString(_userKey);
    if (userJson == null) return null;

    try {
      final decoded = jsonDecode(userJson);
      if (decoded is! Map<String, dynamic>) return null;
      return User.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> login(String phone, String code) async {
    final mockToken = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
    final existingUser = getCurrentUser();
    final user = User(
      userId: _prefs.getString(_currentUserIdKey) ?? existingUser?.userId ?? 'user_eleanor',
      phone: phone,
      email: existingUser?.email ?? '',
      name: existingUser?.name ?? getUserName(),
      avatar: existingUser?.avatar,
      familyId: _prefs.getString(_familyIdKey) ?? existingUser?.familyId ?? '',
      role: existingUser?.role ?? 'Head of House',
      createdAt: existingUser?.createdAt ?? DateTime.now(),
    );

    await _prefs.setString(_tokenKey, mockToken);
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
    await _prefs.setBool(_isLoggedInKey, true);
  }

  Future<void> logout() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
    await _prefs.setBool(_isLoggedInKey, false);
  }

  Future<void> updateUserName(String name) async {
    final currentUser = getCurrentUser();
    if (currentUser != null) {
      final updatedUser = User(
        userId: currentUser.userId,
        phone: currentUser.phone,
        email: currentUser.email,
        name: name,
        avatar: currentUser.avatar,
        familyId: currentUser.familyId,
        role: currentUser.role,
        createdAt: currentUser.createdAt,
      );
      await _prefs.setString(_userKey, jsonEncode(updatedUser.toJson()));
    }
    await _prefs.setString('user_name', name);
  }

  String getUserName() {
    return getCurrentUser()?.name ?? _prefs.getString('user_name') ?? 'Eleanor Vance';
  }
}
