class Family {
  final String familyId;
  final String name;
  final String inviteCode;
  final String createdBy;
  final DateTime createdAt;

  const Family({
    required this.familyId,
    required this.name,
    required this.inviteCode,
    required this.createdBy,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'family_id': familyId,
      'name': name,
      'invite_code': inviteCode,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Family.fromJson(Map<String, dynamic> json) {
    return Family(
      familyId: json['family_id'] as String,
      name: json['name'] as String,
      inviteCode: json['invite_code'] as String,
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
