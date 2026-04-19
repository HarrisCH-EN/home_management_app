import 'package:hive_flutter/hive_flutter.dart';
import 'package:home_management_app/data/models/item_transaction.dart';

class TransactionRepository {
  static const String _boxName = 'transactions';
  late Box<ItemTransaction> _box;

  Future<void> init() async {
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ItemTransactionAdapter());
    }
    _box = await Hive.openBox<ItemTransaction>(_boxName);
  }

  Future<void> addTransaction(ItemTransaction tx) async {
    await _box.put(tx.txId, tx);
  }

  List<ItemTransaction> listByItem(String itemId, {int limit = 10}) {
    final all = _box.values
        .where((tx) => tx.itemId == itemId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all.take(limit).toList();
  }

  List<ItemTransaction> getAll() {
    return _box.values.toList();
  }
}
