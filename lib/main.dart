import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/app.dart';
import 'package:home_management_app/core/services/notification_service.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';
import 'package:home_management_app/data/repositories/family_repository.dart';
import 'package:home_management_app/data/repositories/import_preferences_repository.dart';
import 'package:home_management_app/data/repositories/item_repository.dart';
import 'package:home_management_app/data/repositories/shopping_repository.dart';
import 'package:home_management_app/data/repositories/transaction_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final itemRepo = ItemRepository();
  await itemRepo.init();

  final transactionRepo = TransactionRepository();
  await transactionRepo.init();

  final authRepo = AuthRepository();
  await authRepo.init();

  final familyRepo = FamilyRepository();
  await familyRepo.init();

  final shoppingRepo = ShoppingRepository();
  await shoppingRepo.init();

  final importPreferencesRepo = ImportPreferencesRepository();
  await importPreferencesRepo.init();

  await NotificationService().initialize();
  final notificationService = NotificationService();
  if (notificationService.settings.enabled) {
    await notificationService.rescheduleAll(itemRepo.getAll());
  }

  runApp(
    ProviderScope(
      overrides: [
        itemRepositoryProvider.overrideWithValue(itemRepo),
        transactionRepositoryProvider.overrideWithValue(transactionRepo),
        authRepositoryProvider.overrideWithValue(authRepo),
        familyRepositoryProvider.overrideWithValue(familyRepo),
        shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
        importPreferencesRepositoryProvider.overrideWithValue(
          importPreferencesRepo,
        ),
      ],
      child: const App(),
    ),
  );
}
