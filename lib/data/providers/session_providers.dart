import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/data/models/family.dart' as app_family;
import 'package:home_management_app/data/models/user.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';
import 'package:home_management_app/data/repositories/family_repository.dart';

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  throw UnimplementedError('Must be overridden when family features are re-enabled');
});

class SessionMember {
  final String userId;
  final String name;
  final String role;

  const SessionMember({
    required this.userId,
    required this.name,
    required this.role,
  });
}

final currentAuthSessionProvider = Provider<AuthSession?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.valueOrNull;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(currentAuthSessionProvider)?.user;
});

final currentUserProfileProvider = Provider<User?>((ref) {
  return ref.watch(currentUserProvider);
});

final currentFamilyProvider = Provider<app_family.Family?>((ref) {
  return null;
});

final familyMembersProvider = Provider<List<SessionMember>>((ref) {
  final user = ref.watch(currentUserProfileProvider);
  if (user == null || user.userId.isEmpty) {
    return const <SessionMember>[];
  }
  return <SessionMember>[
    SessionMember(
      userId: user.userId,
      name: user.displayName,
      role: user.role.isNotEmpty ? user.role : 'owner',
    ),
  ];
});

final memberNameByIdProvider = Provider<Map<String, String>>((ref) {
  final members = ref.watch(familyMembersProvider);
  return {for (final member in members) member.userId: member.name};
});

final currentUserIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProfileProvider);
  if (user != null && user.userId.isNotEmpty) {
    return user.userId;
  }
  return 'local_user';
});

final currentUserNameProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProfileProvider);
  if (user != null && user.displayName.isNotEmpty) {
    return user.displayName;
  }
  return 'User';
});

final currentUserPhoneProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProfileProvider);
  return user?.phone.isNotEmpty == true ? user!.phone : null;
});

final currentUserAvatarProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProfileProvider);
  return user?.avatarUrl;
});

final currentUserNeedsProfileSetupProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProfileProvider);
  return user?.needsProfileSetup ?? false;
});

final currentFamilyIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProfileProvider);
  return user?.familyId ?? '';
});
