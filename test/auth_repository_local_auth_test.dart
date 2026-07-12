import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:home_management_app/data/repositories/auth_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('registerLocally persists a local session that can be restored', () async {
    final repository = await _buildRepository();

    final session = await repository.registerLocally(
      phone: '13800138000',
      username: 'solo-user',
      password: 'pass1234',
    );

    expect(session.user.phone, '13800138000');
    expect(session.user.username, 'solo-user');
    expect(session.user.familyId, '');
    expect(session.user.role, 'owner');
    expect(repository.restoreSession()?.user.userId, session.user.userId);

    final reloaded = await _buildRepository();
    expect(reloaded.restoreSession()?.user.username, 'solo-user');
  });

  test('local auth supports logout and signing back in with username or phone', () async {
    final repository = await _buildRepository();

    await repository.registerLocally(
      phone: '13800138000',
      username: 'solo-user',
      password: 'pass1234',
    );
    await repository.logout();

    expect(repository.restoreSession(), isNull);

    final byUsername = await repository.loginWithPassword(
      login: 'solo-user',
      password: 'pass1234',
    );
    expect(byUsername.user.username, 'solo-user');

    await repository.logout();

    final byPhone = await repository.loginWithPassword(
      login: '13800138000',
      password: 'pass1234',
    );
    expect(byPhone.user.phone, '13800138000');
  });

  test('registerLocally rejects duplicate phone numbers and usernames', () async {
    final repository = await _buildRepository();

    await repository.registerLocally(
      phone: '13800138000',
      username: 'solo-user',
      password: 'pass1234',
    );

    expect(
      () => repository.registerLocally(
        phone: '13800138000',
        username: 'another-user',
        password: 'pass5678',
      ),
      throwsA(isA<FormatException>()),
    );

    expect(
      () => repository.registerLocally(
        phone: '13900139000',
        username: 'solo-user',
        password: 'pass5678',
      ),
      throwsA(isA<FormatException>()),
    );
  });
}

Future<AuthRepository> _buildRepository() async {
  final repository = AuthRepository();
  await repository.init();
  return repository;
}
