class User {
  final String userId;
  final String phone;
  final String email;
  final String name;
  final String? avatar;
  final String familyId;
  final String role;
  final DateTime createdAt;
  final String authProvider;
  final String? wechatOpenId;
  final String? wechatUnionId;
  final DateTime? lastSyncedAt;
  final String username;
  final String? localAvatarPath;
  final String passwordHash;
  final bool profileCompleted;
  final DateTime? phoneVerifiedAt;
  final DateTime? lastLoginAt;

  const User({
    required this.userId,
    this.phone = '',
    this.email = '',
    required this.name,
    this.avatar,
    this.familyId = '',
    this.role = 'member',
    required this.createdAt,
    this.authProvider = 'phone',
    this.wechatOpenId,
    this.wechatUnionId,
    this.lastSyncedAt,
    this.username = '',
    this.localAvatarPath,
    this.passwordHash = '',
    this.profileCompleted = false,
    this.phoneVerifiedAt,
    this.lastLoginAt,
  });

  String get displayName => username.isNotEmpty ? username : name;
  String? get avatarUrl => localAvatarPath?.isNotEmpty == true ? localAvatarPath : avatar;
  bool get isWeChatUser => authProvider == 'wechat';
  bool get hasPassword => passwordHash.isNotEmpty;
  bool get needsProfileSetup => !profileCompleted;

  User copyWith({
    String? userId,
    String? phone,
    String? email,
    String? name,
    String? avatar,
    String? familyId,
    String? role,
    DateTime? createdAt,
    String? authProvider,
    String? wechatOpenId,
    String? wechatUnionId,
    DateTime? lastSyncedAt,
    String? username,
    String? localAvatarPath,
    String? passwordHash,
    bool? profileCompleted,
    DateTime? phoneVerifiedAt,
    DateTime? lastLoginAt,
  }) {
    return User(
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      familyId: familyId ?? this.familyId,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      authProvider: authProvider ?? this.authProvider,
      wechatOpenId: wechatOpenId ?? this.wechatOpenId,
      wechatUnionId: wechatUnionId ?? this.wechatUnionId,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      username: username ?? this.username,
      localAvatarPath: localAvatarPath ?? this.localAvatarPath,
      passwordHash: passwordHash ?? this.passwordHash,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      phoneVerifiedAt: phoneVerifiedAt ?? this.phoneVerifiedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'phone': phone,
      'email': email,
      'name': name,
      'avatar': avatar,
      'family_id': familyId,
      'role': role,
      'created_at': createdAt.toIso8601String(),
      'auth_provider': authProvider,
      'wechat_open_id': wechatOpenId,
      'wechat_union_id': wechatUnionId,
      'last_synced_at': lastSyncedAt?.toIso8601String(),
      'username': username,
      'local_avatar_path': localAvatarPath,
      'password_hash': passwordHash,
      'profile_completed': profileCompleted,
      'phone_verified_at': phoneVerifiedAt?.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final fallbackName = (json['name'] ?? json['nickname'] ?? 'User') as String;
    final fallbackAvatar = (json['avatar'] ?? json['avatar_url']) as String?;
    return User(
      userId: (json['user_id'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      name: fallbackName,
      avatar: fallbackAvatar,
      familyId: (json['family_id'] ?? '') as String,
      role: (json['role'] ?? 'member') as String,
      createdAt: DateTime.tryParse((json['created_at'] ?? '') as String) ?? DateTime.now(),
      authProvider: (json['auth_provider'] ?? (json['wechat_open_id'] != null ? 'wechat' : 'phone')) as String,
      wechatOpenId: json['wechat_open_id'] as String?,
      wechatUnionId: json['wechat_union_id'] as String?,
      lastSyncedAt: json['last_synced_at'] == null
          ? null
          : DateTime.tryParse(json['last_synced_at'] as String),
      username: (json['username'] ?? fallbackName) as String,
      localAvatarPath: json['local_avatar_path'] as String?,
      passwordHash: (json['password_hash'] ?? '') as String,
      profileCompleted: (json['profile_completed'] as bool?) ?? false,
      phoneVerifiedAt: json['phone_verified_at'] == null
          ? null
          : DateTime.tryParse(json['phone_verified_at'] as String),
      lastLoginAt: json['last_login_at'] == null
          ? null
          : DateTime.tryParse(json['last_login_at'] as String),
    );
  }
}
