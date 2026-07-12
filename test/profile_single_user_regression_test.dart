import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:home_management_app/core/services/notification_service.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/models/user.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';
import 'package:home_management_app/data/repositories/item_repository.dart';
import 'package:home_management_app/features/profile/screens/profile_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(const {'app_lang': 'en'});
  });

  testWidgets(
    'Profile shows local-first single-user tools without theme selector',
    (WidgetTester tester) async {
      await _pumpProfile(tester);

      expect(find.text('Local-first mode'), findsOneWidget);
      expect(find.textContaining('Invite'), findsNothing);

      expect(find.byIcon(Icons.palette_outlined), findsNothing);
      expect(find.text('Theme Preferences'), findsNothing);
      expect(find.text('Light'), findsNothing);
      expect(find.text('Dark'), findsNothing);
    },
  );

  testWidgets('Notification lead days uses a 1 to 10 day slider', (
    WidgetTester tester,
  ) async {
    await NotificationService().updateSettings(
      const NotificationSettings(enabled: true, leadDays: 3),
    );
    await _pumpProfile(tester);
    await _openNotificationSettings(tester);

    final sliderFinder = find.byType(Slider);
    expect(sliderFinder, findsOneWidget);

    final slider = tester.widget<Slider>(sliderFinder);
    expect(slider.min, 1);
    expect(slider.max, 10);
    expect(slider.divisions, 9);
    expect(slider.value, 3);
  });

  testWidgets('Notification settings save confirmation is shown immediately', (
    WidgetTester tester,
  ) async {
    final saveCompleter = Completer<void>();

    await NotificationService().updateSettings(
      const NotificationSettings(enabled: false, leadDays: 3),
    );
    await _pumpProfile(
      tester,
      items: const [],
      additionalOverrides: [
        notificationSettingsSaveProvider.overrideWithValue((settings, items) {
          return saveCompleter.future;
        }),
      ],
    );
    await _openNotificationSettings(tester);

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Notification settings saved'), findsOneWidget);

    saveCompleter.complete();
    await tester.pump();
  });
}

Future<void> _pumpProfile(
  WidgetTester tester, {
  List<Item>? items,
  List<Override> additionalOverrides = const [],
}) async {
  final session = AuthSession(
    token: 'token',
    user: User(
      userId: 'user-1',
      phone: '13800138000',
      name: 'Solo User',
      username: 'solo-user',
      familyId: '',
      role: 'owner',
      createdAt: DateTime(2024, 1, 1),
      profileCompleted: true,
    ),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentAuthSessionProvider.overrideWith((ref) => session),
        itemRepositoryProvider.overrideWithValue(
          _StaticItemRepository(
            items ??
                [
                  Item(
                    itemId: 'item-1',
                    familyId: '',
                    name: 'Coffee Beans',
                    brand: 'Archive Roasters',
                    category: 'Drink_TeaCoffee',
                    quantity: 1,
                    maxQuantity: 2,
                    unit: 'bags',
                    location: 'Pantry',
                    addedBy: 'user-1',
                    price: 48,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ),
                ],
          ),
        ),
        ...additionalOverrides,
      ],
      child: const MaterialApp(home: ProfileScreen()),
    ),
  );

  await tester.pumpAndSettle();
}

Future<void> _openNotificationSettings(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Notification Settings'),
    300,
    scrollable: find.byType(Scrollable),
  );
  await tester.tap(find.text('Notification Settings').first);
  await tester.pumpAndSettle();
}

class _StaticItemRepository extends ItemRepository {
  final List<Item> _items;

  _StaticItemRepository(this._items);

  @override
  List<Item> getAll() => _items;

  @override
  Item? getById(String itemId) {
    for (final item in _items) {
      if (item.itemId == itemId) {
        return item;
      }
    }
    return null;
  }
}
