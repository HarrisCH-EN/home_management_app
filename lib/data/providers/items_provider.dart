import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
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
  ref.watch(dataVersionProvider);
  final repo = ref.watch(itemRepositoryProvider);
  return repo.getAll();
});

final itemsByCategoryProvider = FutureProvider.family<List<Item>, String?>(
  (ref, category) async {
    ref.watch(dataVersionProvider);
    final repo = ref.watch(itemRepositoryProvider);
    if (category == null || category == 'All') return repo.getAll();
    return repo.getByCategory(category);
  },
);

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

final searchedItemsProvider = FutureProvider.family<List<Item>, String>(
  (ref, query) async {
    final s = S(ref.watch(l10nProvider));
    final items = await ref.watch(allItemsProvider.future);
    return searchItemsByQuery(items, query, s);
  },
);

List<Item> searchItemsByQuery(List<Item> items, String query, S s) {
  final normalizedQuery = normalizeSearchText(query);
  if (normalizedQuery.isEmpty) {
    return List<Item>.from(items)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  final scored = items
      .map((item) => (item: item, score: _matchScore(item, normalizedQuery, s)))
      .where((entry) => entry.score > 0)
      .toList()
    ..sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;

      final byUpdatedAt = b.item.updatedAt.compareTo(a.item.updatedAt);
      if (byUpdatedAt != 0) return byUpdatedAt;

      return a.item.name.compareTo(b.item.name);
    });

  return scored.map((entry) => entry.item).toList();
}

String normalizeSearchText(String value) {
  return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

int _matchScore(Item item, String query, S s) {
  final candidates = [
    (text: item.name, weight: 120),
    (text: item.brand, weight: 90),
    (text: item.location, weight: 70),
    (text: s.location(item.location), weight: 60),
  ];

  var best = 0;
  for (final candidate in candidates) {
    final normalized = normalizeSearchText(candidate.text);
    if (normalized.isEmpty) continue;

    if (normalized == query) {
      best = best < candidate.weight + 60 ? candidate.weight + 60 : best;
      continue;
    }

    if (normalized.startsWith(query)) {
      best = best < candidate.weight + 40 ? candidate.weight + 40 : best;
      continue;
    }

    if (normalized.contains(query)) {
      best = best < candidate.weight + 20 ? candidate.weight + 20 : best;
      continue;
    }

    if (_tokenMatches(normalized, query)) {
      best = best < candidate.weight + 10 ? candidate.weight + 10 : best;
      continue;
    }

    if (_isSubsequence(query, normalized)) {
      best = best < candidate.weight ? candidate.weight : best;
    }
  }

  return best;
}

bool _tokenMatches(String normalizedText, String normalizedQuery) {
  final tokens = normalizedText.split(' ');
  return tokens.any((token) => token.contains(normalizedQuery));
}

bool _isSubsequence(String query, String text) {
  if (query.isEmpty) return true;

  var textIndex = 0;
  var queryIndex = 0;

  while (textIndex < text.length && queryIndex < query.length) {
    if (text[textIndex] == query[queryIndex]) {
      queryIndex++;
    }
    textIndex++;
  }

  return queryIndex == query.length;
}

class ItemsNotifier extends StateNotifier<AsyncValue<List<Item>>> {
  final ItemRepository _repository;
  final Ref _ref;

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

  String _itemKey(String name, String brand, String category) {
    final normalizedName = name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final normalizedBrand = brand.trim().toLowerCase();
    return '$category::$normalizedBrand::$normalizedName';
  }

  Future<void> addItem(Item item) async {
    try {
      final existing = _repository.findByNameAndBrand(item.name, item.brand, item.category);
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
      rethrow;
    }
  }

  Future<void> addItems(List<Item> items) async {
    try {
      final now = DateTime.now();
      final existingByKey = <String, Item>{
        for (final existing in _repository.getAll())
          _itemKey(existing.name, existing.brand, existing.category): existing,
      };
      final pendingByKey = <String, Item>{};

      for (final item in items) {
        final key = _itemKey(item.name, item.brand, item.category);
        final base = pendingByKey[key] ?? existingByKey[key];

        if (base != null) {
          final totalQty = base.quantity + item.quantity;
          pendingByKey[key] = base.copyWith(
            quantity: totalQty,
            maxQuantity: totalQty,
            updatedAt: now,
            location: item.location,
            unit: item.unit,
            price: item.price ?? base.price,
            brand: item.brand.isNotEmpty ? item.brand : base.brand,
            imageUrl: item.imageUrl ?? base.imageUrl,
          );
        } else {
          pendingByKey[key] = item.copyWith(
            maxQuantity: item.quantity,
            updatedAt: now,
          );
        }
      }

      for (final item in pendingByKey.values) {
        await _repository.addItem(item);
      }
      await loadItems();
      _bumpVersion();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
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
        _bumpVersion();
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
