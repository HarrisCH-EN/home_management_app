import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:home_management_app/data/models/user.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';

void main() {
  test('single-user session providers derive safe local values without family repo', () {
    final user = User(
      userId: 'user-1',
      phone: '13800138000',
      name: 'Solo User',
      username: 'solo-user',
      familyId: '',
      role: 'owner',
      createdAt: DateTime(2024, 1, 1),
      profileCompleted: true,
    );
    final session = AuthSession(token: 'token', user: user);

    final container = ProviderContainer(
      overrides: [
        currentAuthSessionProvider.overrideWith((ref) => session),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(currentFamilyProvider), isNull);
    expect(container.read(currentUserIdProvider), 'user-1');
    expect(container.read(currentFamilyIdProvider), '');

    final members = container.read(familyMembersProvider);
    expect(members, hasLength(1));
    expect(members.single.userId, 'user-1');
    expect(members.single.name, 'solo-user');
    expect(members.single.role, 'owner');
    expect(container.read(memberNameByIdProvider), {'user-1': 'solo-user'});
  });

  test('single-user session providers fall back safely when signed out', () {
    final container = ProviderContainer(
      overrides: [
        currentAuthSessionProvider.overrideWith((ref) => null),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(currentFamilyProvider), isNull);
    expect(container.read(familyMembersProvider), isEmpty);
    expect(container.read(memberNameByIdProvider), isEmpty);
    expect(container.read(currentUserIdProvider), 'local_user');
    expect(container.read(currentFamilyIdProvider), '');
  });
}
