import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/repositories/item_repository.dart';

/// The single source of truth for ItemRepository.
/// Override in ProviderScope with the initialized instance from main().
final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  throw UnimplementedError('Must be overridden in main()');
});

/// Incremented after every data mutation to notify dependent providers.
final dataVersionProvider = StateProvider<int>((ref) => 0);

final allItemsProvider = FutureProvider<List<Item>>((ref) async {
  ref.watch(dataVersionProvider); // listen for version changes
  final repo = ref.watch(itemRepositoryProvider);
  return repo.getAll();
});

final itemsByCategoryProvider = FutureProvider.family<List<Item>, String?>((
  ref,
  category,
) async {
  ref.watch(dataVersionProvider);
  final repo = ref.watch(itemRepositoryProvider);
  if (category == null || category == 'All') return repo.getAll();
  return repo.getByCategory(category);
});

final expiringItemsProvider = FutureProvider<List<Item>>((ref) async {
  ref.watch(dataVersionProvider);
  final repo = ref.watch(itemRepositoryProvider);
  return repo.getExpiringItems();
});

final lowStockItemsProvider = FutureProvider<List<Item>>((ref) async {
  ref.watch(dataVersionProvider);
  final repo = ref.watch(itemRepositoryProvider);
  return repo.getLowStockItems();
});

final recentlyAddedProvider = FutureProvider<List<Item>>((ref) async {
  ref.watch(dataVersionProvider);
  final repo = ref.watch(itemRepositoryProvider);
  return repo.getRecentlyAdded();
});

final itemByIdProvider = FutureProvider.family<Item?, String>((
  ref,
  itemId,
) async {
  ref.watch(dataVersionProvider);
  final repo = ref.watch(itemRepositoryProvider);
  return repo.getById(itemId);
});

class ItemsNotifier extends StateNotifier<AsyncValue<List<Item>>> {
  final ItemRepository _repository;
  final StateNotifierProviderRef _ref;

  ItemsNotifier(this._repository, this._ref)
    : super(const AsyncValue.loading()) {
    loadItems();
  }

  Future<void> loadItems() async {
    state = const AsyncValue.loading();
    try {
      final items = _repository.getAll();
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void _bumpVersion() {
    _ref.read(dataVersionProvider.notifier).state++;
  }

  Future<void> addItem(Item item) async {
    try {
      final existing = _repository.findByName(item.name, item.category);
      if (existing != null) {
        final totalQty = existing.quantity + item.quantity;
        final merged = existing.copyWith(
          quantity: totalQty,
          maxQuantity: totalQty,
          updatedAt: DateTime.now(),
        );
        await _repository.updateItem(merged);
      } else {
        final newItem = item.copyWith(maxQuantity: item.quantity);
        await _repository.addItem(newItem);
      }
      await loadItems();
      _bumpVersion();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateItem(Item item) async {
    try {
      await _repository.updateItem(item);
      await loadItems();
      _bumpVersion();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteItem(String itemId) async {
    try {
      await _repository.deleteItem(itemId);
      await loadItems();
      _bumpVersion();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> useOneItem(String itemId) async {
    try {
      final item = _repository.getById(itemId);
      if (item != null && item.quantity > 0) {
        final updated = item.copyWith(
          quantity: item.quantity - 1,
          updatedAt: DateTime.now(),
        );
        await _repository.updateItem(updated);
        await loadItems();
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final itemsNotifierProvider =
    StateNotifierProvider<ItemsNotifier, AsyncValue<List<Item>>>((ref) {
      final repo = ref.watch(itemRepositoryProvider);
      return ItemsNotifier(repo, ref);
    });
