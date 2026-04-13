import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/data/models/shopping_list_item.dart';
import 'package:home_management_app/data/repositories/import_preferences_repository.dart';
import 'package:home_management_app/data/repositories/shopping_repository.dart';

final shoppingRepositoryProvider = Provider<ShoppingRepository>((ref) {
  throw UnimplementedError('Must be overridden in main()');
});

final importPreferencesRepositoryProvider = Provider<ImportPreferencesRepository>((
  ref,
) {
  throw UnimplementedError('Must be overridden in main()');
});

class ShoppingListNotifier extends StateNotifier<List<ShoppingListItem>> {
  final ShoppingRepository _repository;

  ShoppingListNotifier(this._repository) : super(_repository.getAll());

  Future<void> togglePurchased(String listId) async {
    final updated = [
      for (final item in state)
        if (item.listId == listId)
          item.copyWith(purchased: !item.purchased)
        else
          item,
    ];
    state = updated;
    await _repository.saveAll(updated);
  }

  Future<void> removeItem(String listId) async {
    final updated = state.where((item) => item.listId != listId).toList();
    state = updated;
    await _repository.saveAll(updated);
  }

  Future<void> addItem(ShoppingListItem item) async {
    final updated = [...state, item];
    state = updated;
    await _repository.saveAll(updated);
  }

  Future<void> addItems(List<ShoppingListItem> items) async {
    final updated = [...state, ...items];
    state = updated;
    await _repository.saveAll(updated);
  }
}

final shoppingListProvider =
    StateNotifierProvider<ShoppingListNotifier, List<ShoppingListItem>>((ref) {
      final repo = ref.watch(shoppingRepositoryProvider);
      return ShoppingListNotifier(repo);
    });
