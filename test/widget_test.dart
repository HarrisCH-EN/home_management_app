import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';
import 'package:home_management_app/data/repositories/import_preferences_repository.dart';
import 'package:home_management_app/data/repositories/item_repository.dart';
import 'package:home_management_app/features/add_item/screens/add_item_screen.dart';
import 'package:home_management_app/features/auth/screens/login_screen.dart';
import 'package:home_management_app/features/item_detail/screens/item_detail_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Login screen uses password auth flow and no verification code UI', (
    WidgetTester tester,
  ) async {
    final authRepository = await _buildAuthRepository(
      initialValues: const {'app_lang': 'en'},
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
        ],
        child: const MaterialApp(
          home: LoginScreen(showDebugVerificationCodes: false),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final loginIdentifierField = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.key == const Key('login_identifier_field'),
    );
    final loginPasswordField = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.key == const Key('login_password_field'),
    );

    expect(loginIdentifierField, findsOneWidget);
    expect(loginPasswordField, findsOneWidget);
    expect(find.text('Send Code'), findsNothing);
    expect(find.text('Verification Code'), findsNothing);

    await tester.tap(find.byType(InkWell).at(1));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) => widget is TextField && widget.key == const Key('register_phone_field'),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is TextField && widget.key == const Key('register_username_field'),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is TextField && widget.key == const Key('register_password_field'),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is TextField && widget.key == const Key('register_confirm_password_field'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Add item screen does not render barcode scan affordance', (
    WidgetTester tester,
  ) async {
    final importPreferencesRepository =
        await _buildImportPreferencesRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          importPreferencesRepositoryProvider.overrideWithValue(
            importPreferencesRepository,
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: AddItemScreen())),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Scan Barcode'), findsNothing);
    expect(find.byIcon(Icons.qr_code_scanner), findsNothing);
  });

  testWidgets(
    'Notification target degrades safely when the item no longer exists',
    (WidgetTester tester) async {
      final itemRepository = _MissingItemRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            itemRepositoryProvider.overrideWithValue(itemRepository),
            currentUserIdProvider.overrideWith((ref) => 'user-1'),
            memberNameByIdProvider.overrideWith(
              (ref) => const <String, String>{},
            ),
          ],
          child: const MaterialApp(
            home: ItemDetailScreen(itemId: 'missing-item'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final s = S(AppLang.zh);
      expect(find.text(s.detailNotFound), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Add item screen renders brand field and prefills when editing', (
    WidgetTester tester,
  ) async {
    final importPreferencesRepository =
        await _buildImportPreferencesRepository();
    final item = Item(
      itemId: 'item-1',
      familyId: '',
      name: 'Honey',
      brand: 'Wild Bloom',
      category: 'Food_Staple',
      quantity: 1,
      maxQuantity: 2,
      unit: 'jars',
      location: 'Pantry',
      addedBy: 'user-1',
      createdAt: DateTime(2024, 1, 1),
      updatedAt: DateTime(2024, 1, 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          importPreferencesRepositoryProvider.overrideWithValue(
            importPreferencesRepository,
          ),
        ],
        child: MaterialApp(
          home: Scaffold(body: AddItemScreen(item: item)),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final brandField = find.byKey(const Key('add_item_brand_field'));
    expect(brandField, findsOneWidget);

    final textField = tester.widget<TextField>(brandField);
    expect(textField.controller?.text, 'Wild Bloom');
  });
}

Future<AuthRepository> _buildAuthRepository({
  Map<String, Object>? initialValues,
}) async {
  SharedPreferences.setMockInitialValues(initialValues ?? {});
  final authRepository = AuthRepository();
  await authRepository.init();
  return authRepository;
}

Future<ImportPreferencesRepository> _buildImportPreferencesRepository() async {
  final repository = ImportPreferencesRepository();
  await repository.init();
  return repository;
}

class _MissingItemRepository extends ItemRepository {
  @override
  Item? getById(String itemId) => null;

  @override
  List<Item> getAll() => const [];
}
