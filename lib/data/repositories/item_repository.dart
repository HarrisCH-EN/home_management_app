import 'package:hive_flutter/hive_flutter.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/models/item_adapter.dart';

class ItemRepository {
  static const String _boxName = 'items';

  late Box<Item> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ItemAdapter());
    _box = await Hive.openBox<Item>(_boxName);
  }

  List<Item> getAll() {
    return _box.values.toList();
  }

  Item? getById(String itemId) {
    return _box.get(itemId);
  }

  Future<void> addItem(Item item) async {
    await _box.put(item.itemId, item);
  }

  Future<void> updateItem(Item item) async {
    await _box.put(item.itemId, item);
  }

  Future<void> deleteItem(String itemId) async {
    await _box.delete(itemId);
  }

  Item? findByName(String name, String category) {
    final q = _normalizeName(name);
    for (final item in _box.values) {
      if (_normalizeName(item.name) == q && item.category == category) {
        return item;
      }
    }
    return null;
  }

  Item? findByNameAndBrand(String name, String brand, String category) {
    final q = _normalizeName(name);
    final b = _normalizeName(brand);
    for (final item in _box.values) {
      if (_normalizeName(item.name) == q &&
          _normalizeName(item.brand) == b &&
          item.category == category) {
        return item;
      }
    }
    return null;
  }

  String _normalizeName(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  List<Item> getByCategory(String category) {
    return _box.values.where((item) => item.category == category).toList();
  }

  List<Item> getByLocation(String location) {
    return _box.values.where((item) => item.location == location).toList();
  }

  List<Item> search(String query) {
    final q = query.toLowerCase();
    return _box.values
        .where(
          (item) =>
              item.name.toLowerCase().contains(q) ||
              item.brand.toLowerCase().contains(q),
        )
        .toList();
  }

  List<Item> getExpiringItems() {
    return _box.values
        .where((item) => item.isExpiringSoon || item.isExpired)
        .toList()
      ..sort((a, b) {
        if (a.expireDate == null) return 1;
        if (b.expireDate == null) return -1;
        return a.expireDate!.compareTo(b.expireDate!);
      });
  }

  List<Item> getLowStockItems() {
    return _box.values.where((item) => item.isLowStock).toList();
  }

  List<Item> getRecentlyAdded({int limit = 6}) {
    final sorted = _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }

  Future<void> seedMockData() async {
    // No mock data to seed
  }
}
