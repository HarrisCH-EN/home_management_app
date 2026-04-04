import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/app.dart';
import 'package:home_management_app/data/repositories/auth_repository.dart';
import 'package:home_management_app/data/repositories/family_repository.dart';
import 'package:home_management_app/data/repositories/item_repository.dart';
import 'package:home_management_app/features/auth/screens/login_screen.dart';
import 'package:home_management_app/features/family/screens/family_screen.dart';

final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  throw UnimplementedError('Must be overridden in main()');
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final itemRepo = ItemRepository();
  await itemRepo.init();
  await itemRepo.seedMockData();

  final authRepo = AuthRepository();
  await authRepo.init();

  final familyRepo = FamilyRepository();
  await familyRepo.init();

  runApp(
    ProviderScope(
      overrides: [
        itemRepositoryProvider.overrideWithValue(itemRepo),
        authRepositoryProvider.overrideWithValue(authRepo),
        familyRepositoryProvider.overrideWithValue(familyRepo),
      ],
      child: const App(),
    ),
  );
}
