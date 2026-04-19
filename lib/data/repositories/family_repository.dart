import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_management_app/data/models/family.dart';
import 'package:home_management_app/data/models/user.dart';
import 'package:uuid/uuid.dart';

class _FamilyMember {
  final String userId;
  final String name;
  final String role;
  final DateTime joinedAt;

  const _FamilyMember({
    required this.userId,
    required this.name,
    required this.role,
    required this.joinedAt,
  });

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'name': name,
    'role': role,
    'joined_at': joinedAt.toIso8601String(),
  };

  factory _FamilyMember.fromJson(Map<String, dynamic> json) {
    return _FamilyMember(
      userId: (json['user_id'] ?? '') as String,
      name: (json['name'] ?? '') as String,
      role: (json['role'] ?? 'member') as String,
      joinedAt:
          DateTime.tryParse((json['joined_at'] ?? '') as String) ?? DateTime.now(),
    );
  }
}

class FamilyRepository {
  static const String _familyKey = 'family_data';
  static const String _membersKey = 'family_members';
  static const String _userIdKey = 'current_user_id';
  static const String _userKey = 'auth_user';
  static const String _phoneUsersKey = 'local_phone_users';
  static const String _familyNameKey = 'family_name';
  static const String _inviteCodeKey = 'family_invite_code';
  static const _uuid = Uuid();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    if (!hasFamily()) {
      await _createDefaultFamily();
    }
  }

  String get currentUserId {
    final currentUser = _getCurrentUser();
    if (currentUser != null && currentUser.userId.isNotEmpty) {
      return currentUser.userId;
    }
    return _prefs.getString(_userIdKey) ?? 'user_eleanor';
  }

  Future<void> setCurrentUserId(String userId) async {
    await _prefs.setString(_userIdKey, userId);
  }

  bool hasFamily() => _prefs.getString(_familyKey) != null;

  Family? getFamily() {
    final familyId = _prefs.getString(_familyKey);
    if (familyId == null || familyId.isEmpty) return null;
    return Family(
      familyId: familyId,
      name: getFamilyName(),
      inviteCode: getInviteCode(),
      createdBy: _prefs.getString(_userIdKey) ?? 'user_eleanor',
      createdAt: DateTime(2024, 1, 1),
    );
  }

  String getFamilyName() => _prefs.getString(_familyNameKey) ?? 'The Vance Manor';

  String getInviteCode() {
    var code = _prefs.getString(_inviteCodeKey);
    if (code == null || code.isEmpty) {
      code = _generateInviteCode();
      _prefs.setString(_inviteCodeKey, code);
    }
    return code;
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return String.fromCharCodes(
      Iterable.generate(
        6,
        (_) => chars.codeUnitAt(_uuid.v4().hashCode.abs() % chars.length),
      ),
    );
  }

  List<Map<String, dynamic>> getMembers() {
    final family = getFamily();
    final members = _readMembers();
    final currentUser = _getCurrentUser();
    if (currentUser != null && family != null) {
      final belongsToCurrentFamily =
          currentUser.familyId.isEmpty || currentUser.familyId == family.familyId;
      final alreadyExists = members.any((m) => m.userId == currentUser.userId);
      if (belongsToCurrentFamily && !alreadyExists) {
        members.insert(
          0,
          _FamilyMember(
            userId: currentUser.userId,
            name: currentUser.displayName,
            role: currentUser.role,
            joinedAt: currentUser.createdAt,
          ),
        );
      }
    }
    return members
        .map(
          (member) => {
            'user_id': member.userId,
            'name': member.name,
            'role': member.role,
          },
        )
        .toList();
  }

  Future<void> addMember(String name, String role) async {
    final members = _readMembers();
    members.add(
      _FamilyMember(
        userId: _uuid.v4(),
        name: name.trim(),
        role: role,
        joinedAt: DateTime.now(),
      ),
    );
    await _saveMembers(members);
  }

  Future<void> removeMember(String userId) async {
    final members = _readMembers();
    members.removeWhere((m) => m.userId == userId);
    await _saveMembers(members);
  }

  Future<bool> joinFamily(String inviteCode, User user) async {
    final family = getFamily();
    if (family == null) return false;

    final normalizedCode = inviteCode.trim().toUpperCase();
    if (normalizedCode.isEmpty || normalizedCode != family.inviteCode.toUpperCase()) {
      return false;
    }

    final joinedUser = user.copyWith(
      familyId: family.familyId,
      role: user.role.isNotEmpty ? user.role : 'member',
      lastSyncedAt: DateTime.now(),
    );
    await _persistUser(joinedUser);

    final members = _readMembers();
    final member = _FamilyMember(
      userId: joinedUser.userId,
      name: joinedUser.displayName,
      role: joinedUser.role,
      joinedAt: DateTime.now(),
    );
    final existingIndex = members.indexWhere((m) => m.userId == joinedUser.userId);
    if (existingIndex >= 0) {
      members[existingIndex] = member;
    } else {
      members.add(member);
    }

    await _saveMembers(members);
    await setCurrentUserId(joinedUser.userId);
    return true;
  }

  Future<void> _saveMembers(List<_FamilyMember> members) async {
    final encoded = members.map((m) => jsonEncode(m.toJson())).toList();
    await _prefs.setStringList(_membersKey, encoded);
  }

  List<_FamilyMember> _readMembers() {
    final encodedMembers = _prefs.getStringList(_membersKey) ?? [];
    if (encodedMembers.isEmpty) {
      return _getDefaultMembers();
    }

    final members = <_FamilyMember>[];
    for (final entry in encodedMembers) {
      final member = _decodeMember(entry);
      if (member != null) {
        members.add(member);
      }
    }
    return members.isEmpty ? _getDefaultMembers() : members;
  }

  _FamilyMember? _decodeMember(String raw) {
    try {
      if (raw.trim().startsWith('{')) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return _FamilyMember.fromJson(decoded);
        }
      }
    } catch (_) {}

    final parts = raw.split('|');
    if (parts.length < 3) return null;
    return _FamilyMember(
      userId: parts[0],
      name: parts[1],
      role: parts[2],
      joinedAt: DateTime.now(),
    );
  }

  List<_FamilyMember> _getDefaultMembers() {
    final currentUser = _getCurrentUser();
    if (currentUser != null && currentUser.userId.isNotEmpty) {
      return [
        _FamilyMember(
          userId: currentUser.userId,
          name: currentUser.displayName,
          role: currentUser.role,
          joinedAt: currentUser.createdAt,
        ),
      ];
    }

    return [
      _FamilyMember(
        userId: 'user_eleanor',
        name: 'Eleanor Vance',
        role: 'Head of House',
        joinedAt: DateTime.fromMillisecondsSinceEpoch(0),
      ),
    ];
  }

  Future<void> _createDefaultFamily() async {
    final familyId = _uuid.v4();
    await _prefs.setString(_familyKey, familyId);
    await _prefs.setString(_familyNameKey, 'The Vance Manor');
    await _prefs.setString(_inviteCodeKey, _generateInviteCode());
  }

  Future<void> updateFamilyName(String name) async {
    await _prefs.setString(_familyNameKey, name);
  }

  User? _getCurrentUser() {
    final userJson = _prefs.getString(_userKey);
    if (userJson == null || userJson.isEmpty) return null;
    try {
      final decoded = jsonDecode(userJson);
      if (decoded is! Map<String, dynamic>) return null;
      return User.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> _persistUser(User user) async {
    final currentUser = _getCurrentUser();
    if (currentUser != null && currentUser.userId == user.userId) {
      await _prefs.setString(_userKey, jsonEncode(user.toJson()));
      await _prefs.setString(_familyKey, user.familyId);
      await _prefs.setString(_userIdKey, user.userId);
    }

    if (user.phone.isEmpty) return;

    Map<String, dynamic> users;
    final rawUsers = _prefs.getString(_phoneUsersKey);
    try {
      final decoded = rawUsers == null ? <String, dynamic>{} : jsonDecode(rawUsers);
      users = decoded is Map<String, dynamic>
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};
    } catch (_) {
      users = <String, dynamic>{};
    }

    users[user.phone] = user.toJson();
    await _prefs.setString(_phoneUsersKey, jsonEncode(users));
  }
}
