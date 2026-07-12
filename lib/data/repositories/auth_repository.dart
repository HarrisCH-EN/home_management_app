import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:home_management_app/data/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  final String token;
  final User user;
  final String? refreshToken;

  const AuthSession({
    required this.token,
    required this.user,
    this.refreshToken,
  });
}

class AuthRepository {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _currentUserIdKey = 'current_user_id';
  static const String _familyIdKey = 'family_data';
  static const String _refreshTokenKey = 'auth_refresh_token';
  static const String _phoneUsersKey = 'local_phone_users';
  static const String _pendingPhoneKey = 'pending_phone_number';
  static const String _pendingCodeKey = 'pending_verification_code';
  static const String _pendingCodeTimeKey = 'pending_verification_code_time';
  static const String _currentAuthStageKey = 'current_auth_stage';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _migrateLegacyData();
  }

  bool get isLoggedIn => restoreSession() != null;

  String? get token => _prefs.getString(_tokenKey);

  User? getCurrentUser() {
    final userJson = _prefs.getString(_userKey);
    if (userJson == null) return null;
    return _decodeUser(userJson);
  }

  AuthSession? restoreSession() {
    final user = getCurrentUser();
    final savedToken = token;
    final refreshToken = _prefs.getString(_refreshTokenKey);
    final legacyLoggedIn = _prefs.getBool(_isLoggedInKey) ?? false;
    if (user == null || savedToken == null || savedToken.isEmpty) {
      return null;
    }
    if (!legacyLoggedIn && savedToken.startsWith('mock_token_')) {
      return null;
    }
    return AuthSession(
      token: savedToken,
      user: user,
      refreshToken: refreshToken,
    );
  }

  String? get pendingPhoneNumber => _prefs.getString(_pendingPhoneKey);

  String get currentAuthStage => _prefs.getString(_currentAuthStageKey) ?? 'signed_out';

  bool get needsProfileSetup => restoreSession()?.user.needsProfileSetup ?? false;

  bool isPhoneRegistered(String phoneOrUsername) {
    final normalized = phoneOrUsername.trim();
    if (normalized.isEmpty) return false;
    return _findUserByLoginId(normalized) != null;
  }

  Future<String> sendPhoneCode(String phone) async {
    final normalizedPhone = _normalizePhone(phone);
    if (normalizedPhone.isEmpty) {
      throw const FormatException('手机号不能为空');
    }
    if (!isPhoneRegistered(normalizedPhone)) {
      throw const FormatException('该手机号尚未注册');
    }
    final code = _generateVerificationCode(normalizedPhone);
    await _prefs.setString(_pendingPhoneKey, normalizedPhone);
    await _prefs.setString(_pendingCodeKey, code);
    await _prefs.setString(_pendingCodeTimeKey, DateTime.now().toIso8601String());
    return code;
  }

  Future<String> sendRegistrationCode(String phone) async {
    final normalizedPhone = _normalizePhone(phone);
    if (normalizedPhone.isEmpty) {
      throw const FormatException('手机号不能为空');
    }
    if (isPhoneRegistered(normalizedPhone)) {
      throw const FormatException('该手机号已注册');
    }
    final code = _generateVerificationCode(normalizedPhone);
    await _prefs.setString(_pendingPhoneKey, normalizedPhone);
    await _prefs.setString(_pendingCodeKey, code);
    await _prefs.setString(_pendingCodeTimeKey, DateTime.now().toIso8601String());
    return code;
  }

  Future<AuthSession> loginWithPhoneCode(String phone, String code) async {
    final normalizedPhone = _normalizePhone(phone);
    _validatePendingCode(normalizedPhone, code.trim());
    final existingUser = _loadPhoneUser(normalizedPhone);
    if (existingUser == null) {
      throw const FormatException('该手机号尚未注册');
    }
    final now = DateTime.now();
    final user = existingUser.copyWith(
      phone: normalizedPhone,
      authProvider: 'phone',
      lastSyncedAt: now,
      phoneVerifiedAt: now,
      lastLoginAt: now,
    );

    await _savePhoneUser(user);
    final session = AuthSession(
      token: _buildLocalToken('phone', normalizedPhone),
      refreshToken: _buildLocalRefreshToken('phone', normalizedPhone, code),
      user: user,
    );
    await _persistSession(session);
    await _prefs.setString(
      _currentAuthStageKey,
      user.profileCompleted ? 'authenticated' : 'profile_setup_required',
    );
    return session;
  }

  Future<AuthSession> registerWithPhoneCode(String phone, String code) async {
    final normalizedPhone = _normalizePhone(phone);
    _validatePendingCode(normalizedPhone, code.trim());
    if (isPhoneRegistered(normalizedPhone)) {
      throw const FormatException('该手机号已注册');
    }
    final now = DateTime.now();
    final baseName = _buildPhoneDisplayName(normalizedPhone);
    final user = User(
      userId: 'phone_${_digitsOnly(normalizedPhone).ifEmpty('user')}',
      phone: normalizedPhone,
      email: '',
      name: baseName,
      username: baseName,
      avatar: null,
      familyId: _prefs.getString(_familyIdKey) ?? '',
      role: 'Head of House',
      createdAt: now,
      authProvider: 'phone',
      profileCompleted: false,
      phoneVerifiedAt: now,
      lastLoginAt: now,
      lastSyncedAt: now,
    );

    await _savePhoneUser(user);
    final session = AuthSession(
      token: _buildLocalToken('phone', normalizedPhone),
      refreshToken: _buildLocalRefreshToken('phone', normalizedPhone, code),
      user: user,
    );
    await _persistSession(session);
    await _prefs.setString(_currentAuthStageKey, 'profile_setup_required');
    return session;
  }

  Future<AuthSession> registerLocally({
    required String phone,
    required String username,
    required String password,
  }) async {
    final normalizedPhone = _normalizePhone(phone);
    final cleanUsername = username.trim();
    final cleanPassword = password.trim();

    if (normalizedPhone.isEmpty) {
      throw const FormatException('请输入手机号');
    }
    if (cleanUsername.isEmpty) {
      throw const FormatException('请输入用户名');
    }
    if (cleanPassword.length < 4) {
      throw const FormatException('密码至少 4 位');
    }
    if (_loadPhoneUser(normalizedPhone) != null) {
      throw const FormatException('该手机号已注册');
    }
    if (_findUserByUsername(cleanUsername) != null) {
      throw const FormatException('该用户名已被使用');
    }

    final now = DateTime.now();
    final user = User(
      userId: 'local_${normalizedPhone}_$cleanUsername',
      phone: normalizedPhone,
      name: cleanUsername,
      username: cleanUsername,
      familyId: '',
      role: 'owner',
      createdAt: now,
      authProvider: 'phone',
      passwordHash: _hashPassword(cleanPassword),
      profileCompleted: true,
      phoneVerifiedAt: now,
      lastLoginAt: now,
      lastSyncedAt: now,
    );

    await _savePhoneUser(user);
    final session = AuthSession(
      token: _buildLocalToken('password', user.userId),
      refreshToken: _buildLocalRefreshToken(
        'password',
        user.userId,
        now.toIso8601String(),
      ),
      user: user,
    );
    await _persistSession(session);
    await _prefs.setString(_currentAuthStageKey, 'authenticated');
    return session;
  }

  Future<AuthSession> loginWithPassword({
    required String login,
    required String password,
  }) async {
    final normalizedLogin = login.trim();
    if (normalizedLogin.isEmpty || password.isEmpty) {
      throw const FormatException('用户名/手机号和密码不能为空');
    }

    final existingUser = _findUserByLoginId(normalizedLogin);
    if (existingUser == null) {
      throw const FormatException('账号不存在');
    }
    if (!existingUser.hasPassword) {
      throw const FormatException('该账号尚未设置密码');
    }
    if (existingUser.passwordHash != _hashPassword(password)) {
      throw const FormatException('密码错误');
    }

    final now = DateTime.now();
    final user = existingUser.copyWith(lastLoginAt: now, lastSyncedAt: now);
    await _savePhoneUser(user);
    final session = AuthSession(
      token: _buildLocalToken('password', user.userId),
      refreshToken: _buildLocalRefreshToken('password', user.userId, now.toIso8601String()),
      user: user,
    );
    await _persistSession(session);
    await _prefs.setString(
      _currentAuthStageKey,
      user.profileCompleted ? 'authenticated' : 'profile_setup_required',
    );
    return session;
  }

  Future<AuthSession> completeProfileSetup({
    required String username,
    required String password,
    String? avatarPath,
  }) async {
    final session = restoreSession();
    if (session == null) {
      throw const FormatException('未找到待完善的登录会话');
    }

    final cleanUsername = username.trim();
    if (cleanUsername.isEmpty) {
      throw const FormatException('用户名不能为空');
    }
    if (password.trim().length < 4) {
      throw const FormatException('密码至少 4 位');
    }

    final now = DateTime.now();
    final normalizedAvatarPath = avatarPath?.trim();
    final updatedUser = session.user.copyWith(
      username: cleanUsername,
      name: cleanUsername,
      localAvatarPath: normalizedAvatarPath != null && normalizedAvatarPath.isNotEmpty
          ? normalizedAvatarPath
          : session.user.localAvatarPath,
      passwordHash: _hashPassword(password.trim()),
      profileCompleted: true,
      lastLoginAt: now,
      lastSyncedAt: now,
    );

    await _savePhoneUser(updatedUser);
    final updatedSession = AuthSession(
      token: _buildLocalToken('password', updatedUser.userId),
      refreshToken: _buildLocalRefreshToken('password', updatedUser.userId, now.toIso8601String()),
      user: updatedUser,
    );
    await _persistSession(updatedSession);
    await _prefs.setString(_currentAuthStageKey, 'authenticated');
    return updatedSession;
  }

  Future<String> sendPasswordResetCode(String phone) async {
    return sendPhoneCode(phone);
  }

  Future<AuthSession> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    final normalizedPhone = _normalizePhone(phone);
    _validatePendingCode(normalizedPhone, code.trim());
    final existingUser = _loadPhoneUser(normalizedPhone);
    if (existingUser == null) {
      throw const FormatException('账号不存在');
    }
    if (newPassword.trim().length < 4) {
      throw const FormatException('密码至少 4 位');
    }

    final now = DateTime.now();
    final updatedUser = existingUser.copyWith(
      passwordHash: _hashPassword(newPassword.trim()),
      profileCompleted: true,
      phoneVerifiedAt: now,
      lastLoginAt: now,
      lastSyncedAt: now,
    );
    await _savePhoneUser(updatedUser);
    final session = AuthSession(
      token: _buildLocalToken('password', updatedUser.userId),
      refreshToken: _buildLocalRefreshToken('password', updatedUser.userId, now.toIso8601String()),
      user: updatedUser,
    );
    await _persistSession(session);
    await _prefs.setString(_currentAuthStageKey, 'authenticated');
    return session;
  }

  Future<void> logout() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_refreshTokenKey);
    await _prefs.remove(_userKey);
    await _prefs.setBool(_isLoggedInKey, false);
    await _prefs.setString(_currentAuthStageKey, 'signed_out');
  }

  Future<void> _persistSession(AuthSession session) async {
    await _prefs.setString(_tokenKey, session.token);
    await _prefs.setString(_userKey, jsonEncode(session.user.toJson()));
    if (session.refreshToken != null && session.refreshToken!.isNotEmpty) {
      await _prefs.setString(_refreshTokenKey, session.refreshToken!);
    } else {
      await _prefs.remove(_refreshTokenKey);
    }
    await _prefs.setBool(_isLoggedInKey, true);
    await _prefs.setString(_currentUserIdKey, session.user.userId);
    if (session.user.familyId.isNotEmpty) {
      await _prefs.setString(_familyIdKey, session.user.familyId);
    }
  }

  Future<void> _migrateLegacyData() async {
    final currentUser = getCurrentUser();
    if (currentUser != null) {
      final migratedUser = _normalizeUser(currentUser);
      if (_userChanged(currentUser, migratedUser)) {
        await _prefs.setString(_userKey, jsonEncode(migratedUser.toJson()));
      }
      if (migratedUser.phone.isNotEmpty) {
        await _savePhoneUser(migratedUser);
      }
    }

    final rawUsers = _prefs.getString(_phoneUsersKey);
    if (rawUsers == null) return;
    try {
      final decoded = jsonDecode(rawUsers);
      if (decoded is! Map<String, dynamic>) return;
      final normalizedUsers = <String, dynamic>{};
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is! Map<String, dynamic>) continue;
        final user = _normalizeUser(User.fromJson(value));
        normalizedUsers[user.phone] = user.toJson();
      }
      await _prefs.setString(_phoneUsersKey, jsonEncode(normalizedUsers));
    } catch (_) {
      await _prefs.remove(_phoneUsersKey);
    }
  }

  User _normalizeUser(User user) {
    final normalizedName = user.name.trim().ifEmpty(_buildPhoneDisplayName(user.phone));
    return user.copyWith(
      authProvider: 'phone',
      name: normalizedName,
      username: user.username.trim().ifEmpty(normalizedName),
      profileCompleted: user.profileCompleted || user.passwordHash.isNotEmpty,
      phoneVerifiedAt: user.phoneVerifiedAt ?? user.lastLoginAt ?? user.createdAt,
    );
  }

  bool _userChanged(User original, User normalized) {
    return jsonEncode(original.toJson()) != jsonEncode(normalized.toJson());
  }

  User? _findUserByLoginId(String login) {
    final normalizedLogin = login.trim();
    if (normalizedLogin.isEmpty) return null;

    final byPhone = _loadPhoneUser(_normalizePhone(normalizedLogin));
    if (byPhone != null) {
      return byPhone;
    }

    return _findUserByUsername(normalizedLogin);
  }

  User? _findUserByUsername(String username) {
    final normalizedUsername = username.trim().toLowerCase();
    if (normalizedUsername.isEmpty) return null;

    final raw = _prefs.getString(_phoneUsersKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      for (final value in decoded.values) {
        if (value is! Map<String, dynamic>) continue;
        final user = User.fromJson(value);
        if (user.username.trim().toLowerCase() == normalizedUsername) {
          return _normalizeUser(user);
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  User? _loadPhoneUser(String phone) {
    if (phone.isEmpty) return null;
    final raw = _prefs.getString(_phoneUsersKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final userJson = decoded[phone];
      if (userJson is! Map<String, dynamic>) return null;
      return _normalizeUser(User.fromJson(userJson));
    } catch (_) {
      return null;
    }
  }

  Future<void> _savePhoneUser(User user) async {
    final raw = _prefs.getString(_phoneUsersKey);
    Map<String, dynamic> users;
    try {
      final decoded = raw == null ? <String, dynamic>{} : jsonDecode(raw);
      users = decoded is Map<String, dynamic>
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};
    } catch (_) {
      users = <String, dynamic>{};
    }
    final normalizedUser = _normalizeUser(user);
    users[normalizedUser.phone] = normalizedUser.toJson();
    await _prefs.setString(_phoneUsersKey, jsonEncode(users));
  }

  User? _decodeUser(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return _normalizeUser(User.fromJson(decoded));
    } catch (_) {
      return null;
    }
  }

  void _validatePendingCode(String normalizedPhone, String code) {
    final savedPhone = _prefs.getString(_pendingPhoneKey);
    final savedCode = _prefs.getString(_pendingCodeKey);
    if (normalizedPhone.isEmpty || code.isEmpty) {
      throw const FormatException('手机号和验证码不能为空');
    }
    if (savedPhone != normalizedPhone || savedCode != code) {
      throw const FormatException('验证码错误');
    }
  }

  String _buildPhoneDisplayName(String phone) {
    final digits = _digitsOnly(phone);
    final suffix = digits.length >= 4 ? digits.substring(digits.length - 4) : digits;
    return suffix.isEmpty ? '本地用户' : '本地用户$suffix';
  }

  String _buildLocalToken(String provider, String seed) {
    final normalizedSeed = _digitsOnly(seed).ifEmpty(seed.replaceAll(' ', '_'));
    return 'local_${provider}_token_$normalizedSeed';
  }

  String _buildLocalRefreshToken(String provider, String seed, String extra) {
    final normalizedSeed = _digitsOnly(seed).ifEmpty(seed.replaceAll(' ', '_'));
    return 'local_${provider}_refresh_${normalizedSeed}_${extra.hashCode.abs()}';
  }

  String _normalizePhone(String value) {
    return _digitsOnly(value.trim());
  }

  String _digitsOnly(String value) {
    return value.replaceAll(RegExp(r'\D'), '');
  }

  String _generateVerificationCode(String seed) {
    final random = Random.secure();
    final code = random.nextInt(900000) + 100000; // 100000-999999
    return code.toString();
  }

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode('local-auth::$password')).toString();
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
