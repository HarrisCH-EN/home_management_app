import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';
import 'package:home_management_app/data/repositories/family_repository.dart';
import 'package:home_management_app/features/auth/screens/login_screen.dart';

void main() {
  testWidgets('Login screen renders without crashing', (WidgetTester tester) async {
    final authRepository = AuthRepository();
    final familyRepository = FamilyRepository();
    await authRepository.init();
    await familyRepository.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          familyRepositoryProvider.overrideWithValue(familyRepository),
        ],
        child: const MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );

    await tester.pump();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('登录'), findsOneWidget);
    expect(find.text('注册新账户'), findsOneWidget);
  });
}
