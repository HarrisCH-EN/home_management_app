import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/services/notification_service.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/models/item_transaction.dart';
import 'package:home_management_app/data/repositories/item_repository.dart';
import 'package:home_management_app/data/repositories/transaction_repository.dart';
import 'package:uuid/uuid.dart';

/// The single source of truth for ItemRepository.
/// Override in ProviderScope with the initialized instance from main().
final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  throw UnimplementedError('Must be overridden in main()');
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  throw UnimplementedError('Must be overridden in main()');
});

abstract interface class ItemNotificationScheduler {
  Future<void> scheduleForItem(Item item);

  Future<void> cancelForItem(String itemId);
}

class NotificationServiceItemScheduler implements ItemNotificationScheduler {
  NotificationServiceItemScheduler({NotificationService? service})
    : _service = service ?? NotificationService();

  final NotificationService _service;

  @override
  Future<void> scheduleForItem(Item item) {
    return _service.scheduleForItem(item);
  }

  @override
  Future<void> cancelForItem(String itemId) {
    return _service.cancelForItem(itemId);
  }
}

final itemNotificationSchedulerProvider = Provider<ItemNotificationScheduler>((
  ref,
) {
  return NotificationServiceItemScheduler();
});

/// Provider to fetch transactions for a specific item.
final itemTransactionsProvider =
    FutureProvider.family<List<ItemTransaction>, String>((ref, itemId) async {
      ref.watch(dataVersionProvider);
      final repo = ref.watch(transactionRepositoryProvider);
      return repo.listByItem(itemId, limit: 10);
    });

/// Incremented after every data mutation to notify dependent providers.
final dataVersionProvider = StateProvider<int>((ref) => 0);

final allItemsProvider = FutureProvider<List<Item>>((ref) async {
  ref.watch(dataVersionProvider);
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

final searchedItemsProvider = FutureProvider.family<List<Item>, String>((
  ref,
  query,
) async {
  final s = S(ref.watch(l10nProvider));
  final items = await ref.watch(allItemsProvider.future);
  return searchItemsByQuery(items, query, s);
});

List<Item> searchItemsByQuery(List<Item> items, String query, S s) {
  final normalizedQuery = normalizeSearchText(query);
  if (normalizedQuery.isEmpty) {
    return List<Item>.from(items)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  final scored =
      items
          .map(
            (item) =>
                (item: item, score: _matchScore(item, normalizedQuery, s)),
          )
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
  final TransactionRepository _txRepo;
  final Ref _ref;
  final ItemNotificationScheduler _notifications;
  static const _uuid = Uuid();

  ItemsNotifier(this._repository, this._txRepo, this._ref, this._notifications)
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

  void _runNotificationTask(Future<void> task) {
    unawaited(
      task.catchError((Object error, StackTrace stackTrace) {
        // Inventory changes are already persisted; notification failures
        // should never surface as unhandled async errors.
      }),
    );
  }

  Future<void> _recordTx({
    required String itemId,
    required TransactionType type,
    required int quantity,
    required TransactionSource source,
    String? note,
  }) async {
    await _txRepo.addTransaction(
      ItemTransaction(
        txId: _uuid.v4(),
        itemId: itemId,
        type: type,
        quantity: quantity,
        timestamp: DateTime.now(),
        operatorId: '',
        note: note,
        source: source,
      ),
    );
  }

  String _itemKey(String name, String brand, String category) {
    final normalizedName = name.trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    final normalizedBrand = brand.trim().toLowerCase();
    return '$category::$normalizedBrand::$normalizedName';
  }

  Future<void> addItem(
    Item item, {
    TransactionSource source = TransactionSource.manual,
  }) async {
    try {
      final existing = _repository.findByNameAndBrand(
        item.name,
        item.brand,
        item.category,
      );
      if (existing != null) {
        final totalQty = existing.quantity + item.quantity;
        // Keep the larger maxQuantity — don't clobber it with totalQty
        final mergedMax = totalQty > existing.maxQuantity
            ? totalQty
            : existing.maxQuantity;
        final merged = existing.copyWith(
          quantity: totalQty,
          maxQuantity: mergedMax,
          // Prefer newer dates from incoming item (fresh restock)
          expireDate: item.expireDate ?? existing.expireDate,
          produceDate: item.produceDate ?? existing.produceDate,
          // Non-null incoming fields override
          location: item.location.isNotEmpty
              ? item.location
              : existing.location,
          imageUrl: item.imageUrl ?? existing.imageUrl,
          price: item.price ?? existing.price,
          notes: (item.notes != null && item.notes!.isNotEmpty)
              ? item.notes
              : existing.notes,
          updatedAt: DateTime.now(),
        );
        await _repository.updateItem(merged);
        await _recordTx(
          itemId: existing.itemId,
          type: TransactionType.stockIn,
          quantity: item.quantity,
          source: source,
        );
        _runNotificationTask(_notifications.scheduleForItem(merged));
      } else {
        // Respect form-provided maxQuantity; fallback to quantity if not set
        final effectiveMax =
            item.maxQuantity > 0 && item.maxQuantity != item.quantity
            ? item.maxQuantity
            : (item.quantity > 0 ? item.quantity : 1);
        final newItem = item.copyWith(maxQuantity: effectiveMax);
        await _repository.addItem(newItem);
        await _recordTx(
          itemId: newItem.itemId,
          type: TransactionType.stockIn,
          quantity: newItem.quantity,
          source: source,
        );
        _runNotificationTask(_notifications.scheduleForItem(newItem));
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
          final mergedMax = totalQty > base.maxQuantity
              ? totalQty
              : base.maxQuantity;
          pendingByKey[key] = base.copyWith(
            quantity: totalQty,
            maxQuantity: mergedMax,
            updatedAt: now,
            location: item.location.isNotEmpty ? item.location : base.location,
            unit: item.unit.isNotEmpty ? item.unit : base.unit,
            price: item.price ?? base.price,
            brand: item.brand.isNotEmpty ? item.brand : base.brand,
            imageUrl: item.imageUrl ?? base.imageUrl,
            // Prefer newer dates from incoming batch
            expireDate: item.expireDate ?? base.expireDate,
            produceDate: item.produceDate ?? base.produceDate,
          );
        } else {
          final effectiveMax =
              item.maxQuantity > 0 && item.maxQuantity != item.quantity
              ? item.maxQuantity
              : (item.quantity > 0 ? item.quantity : 1);
          pendingByKey[key] = item.copyWith(
            maxQuantity: effectiveMax,
            updatedAt: now,
          );
        }
      }

      for (final item in pendingByKey.values) {
        await _repository.addItem(item);
        _runNotificationTask(_notifications.scheduleForItem(item));
      }
      // Record transactions for all batch items
      for (final item in items) {
        // Use the saved item's ID (from pending or existing)
        final key = _itemKey(item.name, item.brand, item.category);
        final saved = pendingByKey[key];
        if (saved != null) {
          await _recordTx(
            itemId: saved.itemId,
            type: TransactionType.stockIn,
            quantity: item.quantity,
            source: TransactionSource.batchImport,
          );
        }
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
      _runNotificationTask(_notifications.scheduleForItem(item));
      await loadItems();
      _bumpVersion();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteItem(String itemId) async {
    try {
      await _repository.deleteItem(itemId);
      _runNotificationTask(_notifications.cancelForItem(itemId));
      await loadItems();
      _bumpVersion();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Consume [amount] units of an item. Returns the updated item on success, null on failure.
  Future<Item?> consumeItem(
    String itemId, {
    int amount = 1,
    String? note,
    TransactionSource source = TransactionSource.quickConsume,
  }) async {
    try {
      final item = _repository.getById(itemId);
      if (item != null && item.quantity > 0) {
        final consumed = amount.clamp(1, item.quantity);
        final updated = item.copyWith(
          quantity: item.quantity - consumed,
          updatedAt: DateTime.now(),
        );
        await _repository.updateItem(updated);
        await _recordTx(
          itemId: itemId,
          type: TransactionType.stockOut,
          quantity: consumed,
          source: source,
          note: note,
        );
        if (updated.quantity <= 0) {
          _runNotificationTask(_notifications.cancelForItem(itemId));
        }
        await loadItems();
        _bumpVersion();
        return updated;
      }
      return null;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Undo a consume by restoring [amount] units.
  Future<void> undoConsume(String itemId, int amount) async {
    try {
      final item = _repository.getById(itemId);
      if (item != null) {
        final updated = item.copyWith(
          quantity: item.quantity + amount,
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
      final txRepo = ref.watch(transactionRepositoryProvider);
      final notifications = ref.watch(itemNotificationSchedulerProvider);
      return ItemsNotifier(repo, txRepo, ref, notifications);
    });
