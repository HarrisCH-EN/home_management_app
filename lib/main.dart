import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/app.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';
import 'package:home_management_app/data/repositories/family_repository.dart';
import 'package:home_management_app/data/repositories/import_preferences_repository.dart';
import 'package:home_management_app/data/repositories/item_repository.dart';
import 'package:home_management_app/data/repositories/shopping_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final itemRepo = ItemRepository();
  await itemRepo.init();
  await itemRepo.seedMockData();

  final authRepo = AuthRepository();
  await authRepo.init();

  final familyRepo = FamilyRepository();
  await familyRepo.init();

  final shoppingRepo = ShoppingRepository();
  await shoppingRepo.init();

  final importPreferencesRepo = ImportPreferencesRepository();
  await importPreferencesRepo.init();

  runApp(
    ProviderScope(
      overrides: [
        itemRepositoryProvider.overrideWithValue(itemRepo),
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
