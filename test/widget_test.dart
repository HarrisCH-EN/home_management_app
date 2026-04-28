import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';
import 'package:home_management_app/data/repositories/family_repository.dart';
import 'package:home_management_app/data/repositories/import_preferences_repository.dart';
import 'package:home_management_app/features/add_item/screens/add_item_screen.dart';
import 'package:home_management_app/features/auth/screens/login_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Login screen renders without crashing', (
    WidgetTester tester,
  ) async {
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
  });

  testWidgets('Add item screen does not render barcode scan affordance', (
    WidgetTester tester,
  ) async {
    final importPreferencesRepository = ImportPreferencesRepository();
    await importPreferencesRepository.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          importPreferencesRepositoryProvider.overrideWithValue(
            importPreferencesRepository,
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: AddItemScreen()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('扫条码'), findsNothing);
    expect(find.text('Scan Barcode'), findsNothing);
  });
}
