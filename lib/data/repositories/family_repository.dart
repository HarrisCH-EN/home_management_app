import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_management_app/data/models/family.dart';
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

  factory _FamilyMember.fromJson(Map<String, dynamic> json) => _FamilyMember(
    userId: json['user_id'] as String,
    name: json['name'] as String,
    role: json['role'] as String,
    joinedAt: DateTime.parse(json['joined_at'] as String),
  );
}

class FamilyRepository {
  static const String _familyKey = 'family_data';
  static const String _membersKey = 'family_members';
  static const String _userIdKey = 'current_user_id';
  static const _uuid = Uuid();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    if (!hasFamily()) {
      await _createDefaultFamily();
    }
  }

  String get currentUserId => _prefs.getString(_userIdKey) ?? 'user_eleanor';

  Future<void> setCurrentUserId(String userId) async {
    await _prefs.setString(_userIdKey, userId);
  }

  bool hasFamily() => _prefs.getString(_familyKey) != null;

  Family? getFamily() {
    final json = _prefs.getString(_familyKey);
    if (json == null) return null;
    return Family.fromJson({
      'family_id': json,
      'name': getFamilyName(),
      'invite_code': getInviteCode(),
      'created_by': 'user_eleanor',
      'created_at': DateTime(2024, 1, 1).toIso8601String(),
    });
  }

  String getFamilyName() =>
      _prefs.getString('family_name') ?? 'The Vance Manor';

  String getInviteCode() {
    var code = _prefs.getString('family_invite_code');
    if (code == null) {
      code = _generateInviteCode();
      _prefs.setString('family_invite_code', code);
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
    final members = _prefs.getStringList(_membersKey) ?? [];
    if (members.isEmpty) {
      return _getDefaultMembers();
    }
    return members.map((m) {
      final parts = m.split('|');
      return {'user_id': parts[0], 'name': parts[1], 'role': parts[2]};
    }).toList();
  }

  List<Map<String, dynamic>> _getDefaultMembers() {
    return [
      {
        'user_id': 'user_eleanor',
        'name': 'Eleanor Vance',
        'role': 'Head of House',
      },
      {'user_id': 'user_james', 'name': 'James Vance', 'role': 'Member'},
      {'user_id': 'user_mom', 'name': 'Margaret Vance', 'role': 'Member'},
      {'user_id': 'user_dad', 'name': 'Robert Vance', 'role': 'Member'},
    ];
  }

  Future<void> addMember(String name, String role) async {
    final members = getMembers();
    final newMember = {'user_id': _uuid.v4(), 'name': name, 'role': role};
    members.add(newMember);
    await _saveMembers(members);
  }

  Future<void> removeMember(String userId) async {
    final members = getMembers();
    members.removeWhere((m) => m['user_id'] == userId);
    await _saveMembers(members);
  }

  Future<void> _saveMembers(List<Map<String, dynamic>> members) async {
    final encoded = members
        .map((m) => '${m['user_id']}|${m['name']}|${m['role']}')
        .toList();
    await _prefs.setStringList(_membersKey, encoded);
  }

  Future<bool> joinFamily(String inviteCode) async {
    final validCode = getInviteCode();
    if (inviteCode.toUpperCase() == validCode.toUpperCase()) {
      return true;
    }
    return false;
  }

  Future<void> _createDefaultFamily() async {
    final familyId = _uuid.v4();
    await _prefs.setString(_familyKey, familyId);
    await _prefs.setString('family_name', 'The Vance Manor');
    await _prefs.setString('family_invite_code', _generateInviteCode());
  }

  Future<void> updateFamilyName(String name) async {
    await _prefs.setString('family_name', name);
  }
}
