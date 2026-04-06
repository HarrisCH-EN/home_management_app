import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/models/shopping_list_item.dart';
import 'package:home_management_app/data/repositories/mock_repository.dart';

final mockRepositoryProvider = Provider<MockRepository>((ref) {
  return MockRepository();
});

final itemsProvider = Provider<List<Item>>((ref) {
  final repo = ref.watch(mockRepositoryProvider);
  return repo.getItems();
});

class ShoppingListNotifier extends StateNotifier<List<ShoppingListItem>> {
  ShoppingListNotifier(MockRepository repo)
    : super(List.from(repo.getShoppingList()));

  void togglePurchased(String listId) {
    state = [
      for (final item in state)
        if (item.listId == listId)
          item.copyWith(purchased: !item.purchased)
        else
          item,
    ];
  }

  void removeItem(String listId) {
    state = state.where((item) => item.listId != listId).toList();
  }

  void addItem(ShoppingListItem item) {
    state = [...state, item];
  }
}

final shoppingListProvider =
    StateNotifierProvider<ShoppingListNotifier, List<ShoppingListItem>>((ref) {
      final repo = ref.watch(mockRepositoryProvider);
      return ShoppingListNotifier(repo);
    });

final expiringItemsProvider = Provider<List<Item>>((ref) {
  final items = ref.watch(itemsProvider);
  return items.where((item) => item.isExpiringSoon || item.isExpired).toList()
    ..sort((a, b) {
      if (a.expireDate == null) return 1;
      if (b.expireDate == null) return -1;
      return a.expireDate!.compareTo(b.expireDate!);
    });
});

final lowStockItemsProvider = Provider<List<Item>>((ref) {
  final items = ref.watch(itemsProvider);
  return items.where((item) => item.isLowStock).toList();
});

final recentlyAddedProvider = Provider<List<Item>>((ref) {
  final items = ref.watch(itemsProvider);
  final sorted = List<Item>.from(items)
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return sorted.take(6).toList();
});

final categoriesProvider = Provider<List<String>>((ref) {
  final items = ref.watch(itemsProvider);
  final categories = items.map((item) => item.category).toSet().toList();
  categories.sort();
  return ['All', ...categories];
});

final filteredItemsProvider = Provider.family<List<Item>, String?>((
  ref,
  category,
) {
  final items = ref.watch(itemsProvider);
  if (category == null || category == 'All') return items;
  return items.where((item) => item.category == category).toList();
});
