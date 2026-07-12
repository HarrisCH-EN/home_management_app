import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:home_management_app/app.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/services/notification_service.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';
import 'package:home_management_app/data/repositories/import_preferences_repository.dart';
import 'package:home_management_app/data/repositories/item_repository.dart';
import 'package:home_management_app/data/repositories/shopping_repository.dart';
import 'package:home_management_app/data/repositories/transaction_repository.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Android smoke', () {
    testWidgets('local single-user 1.0 critical path stays stable', (
      WidgetTester tester,
    ) async {
      final harness = await _AppHarness.create(clearState: true);
      await harness.pump(tester);

      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.byKey(const Key('login_identifier_field')), findsOneWidget);
      expect(find.text('??'), findsNothing);

      await tester.tap(find.byKey(const Key('auth_mode_register')));
      await tester.pumpAndSettle();

      final phone = '13800138000';
      final username = 'smoke_user';
      final password = 'pass1234';

      await tester.enterText(
        find.byKey(const Key('register_phone_field')),
        phone,
      );
      await tester.enterText(
        find.byKey(const Key('register_username_field')),
        username,
      );
      await tester.enterText(
        find.byKey(const Key('register_password_field')),
        password,
      );
      await tester.enterText(
        find.byKey(const Key('register_confirm_password_field')),
        password,
      );
      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      expect(find.byKey(const Key('bottom_nav_home')), findsOneWidget);
      expect(find.byKey(const Key('bottom_nav_inventory')), findsOneWidget);
      expect(find.byKey(const Key('bottom_nav_shopping')), findsOneWidget);
      expect(find.byKey(const Key('bottom_nav_profile')), findsOneWidget);
      expect(find.text('??'), findsNothing);
      expect(find.text('??'), findsNothing);

      await tester.tap(find.byKey(const Key('bottom_nav_profile')));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(find.byKey(const Key('profile_theme_tile')), findsNothing);
      expect(prefs.getString('theme_mode'), isNot(ThemeMode.dark.name));

      await _scrollToAndTap(
        tester,
        find.byKey(const Key('profile_sign_out_button')),
      );
      await tester.tap(
        find.byKey(const Key('profile_sign_out_confirm_button')),
      );
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byKey(const Key('login_identifier_field')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('login_identifier_field')),
        username,
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        password,
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      expect(find.byKey(const Key('bottom_nav_home')), findsOneWidget);
      expect(find.text('??'), findsNothing);

      await tester.tap(find.byKey(const Key('home_manual_add_action')));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byKey(const Key('add_item_brand_field')), findsOneWidget);

      NotificationService().onTapCallback?.call('missing-item');
      await tester.pumpAndSettle(const Duration(seconds: 2));

      final s = S(AppLang.zh);
      expect(find.text(s.detailNotFound), findsOneWidget);
      expect(tester.takeException(), isNull);

      binding.reportData ??= <String, dynamic>{};
      binding.reportData!['android_smoke'] = 'passed';
    });
  });
}

Future<void> _scrollToAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

class _AppHarness {
  _AppHarness({
    required this.itemRepo,
    required this.transactionRepo,
    required this.authRepo,
    required this.shoppingRepo,
    required this.importPreferencesRepo,
  });

  final ItemRepository itemRepo;
  final TransactionRepository transactionRepo;
  final AuthRepository authRepo;
  final ShoppingRepository shoppingRepo;
  final ImportPreferencesRepository importPreferencesRepo;

  static Future<_AppHarness> create({required bool clearState}) async {
    final prefs = await SharedPreferences.getInstance();
    if (clearState) {
      await prefs.clear();
    }
    await prefs.setString('app_lang', 'zh');

    if (clearState) {
      try {
        await Hive.deleteBoxFromDisk('items');
      } catch (_) {}
      try {
        await Hive.deleteBoxFromDisk('transactions');
      } catch (_) {}
    }

    final itemRepo = ItemRepository();
    await itemRepo.init();
    if (clearState) {
      await itemRepo.clearAll();
    }

    final transactionRepo = TransactionRepository();
    await transactionRepo.init();

    final authRepo = AuthRepository();
    await authRepo.init();

    final shoppingRepo = ShoppingRepository();
    await shoppingRepo.init();

    final importPreferencesRepo = ImportPreferencesRepository();
    await importPreferencesRepo.init();

    await NotificationService().initialize();

    return _AppHarness(
      itemRepo: itemRepo,
      transactionRepo: transactionRepo,
      authRepo: authRepo,
      shoppingRepo: shoppingRepo,
      importPreferencesRepo: importPreferencesRepo,
    );
  }

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemRepositoryProvider.overrideWithValue(itemRepo),
          transactionRepositoryProvider.overrideWithValue(transactionRepo),
          authRepositoryProvider.overrideWithValue(authRepo),
          shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
          importPreferencesRepositoryProvider.overrideWithValue(
            importPreferencesRepo,
          ),
        ],
        child: const App(),
      ),
    );
  }
}
