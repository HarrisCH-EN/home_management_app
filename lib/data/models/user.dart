class User {
  final String userId;
  final String phone;
  final String email;
  final String name;
  final String? avatar;
  final String familyId;
  final String role;
  final DateTime createdAt;

  const User({
    required this.userId,
    this.phone = '',
    this.email = '',
    required this.name,
    this.avatar,
    this.familyId = '',
    this.role = 'member',
    required this.createdAt,
  });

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
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'] as String,
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] as String,
      avatar: json['avatar'] as String?,
      familyId: json['family_id'] ?? '',
      role: json['role'] ?? 'member',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
