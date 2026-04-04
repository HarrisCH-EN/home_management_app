import 'package:hive_flutter/hive_flutter.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/models/item_adapter.dart';
import 'package:uuid/uuid.dart';

class ItemRepository {
  static const String _boxName = 'items';
  static const _uuid = Uuid();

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
    if (_box.isNotEmpty) return;

    final mockItems = [
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Wildflower Honey',
        brand: 'Heirloom Pantry Co.',
        category: 'Food',
        quantity: 2,
        maxQuantity: 5,
        unit: 'jars',
        location: 'Kitchen Cabinets',
        expireDate: DateTime.now().add(const Duration(days: 3)),
        lowStockThreshold: 2,
        status: 'unopened',
        addedBy: 'user_mom',
        imageUrl:
            'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=200&h=200&fit=crop',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now(),
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Cold Pressed Olive Oil',
        brand: 'Mediterranean Gold',
        category: 'Food',
        quantity: 4,
        maxQuantity: 4,
        unit: 'bottles',
        location: 'Pantry Shelf A',
        expireDate: DateTime.now().add(const Duration(days: 90)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_dad',
        imageUrl:
            'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=200&h=200&fit=crop',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now(),
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Heritage Tomatoes',
        category: 'Food',
        quantity: 8,
        maxQuantity: 12,
        unit: 'units',
        location: 'Kitchen Counter',
        expireDate: DateTime.now().add(const Duration(days: 1)),
        lowStockThreshold: 3,
        status: 'unopened',
        addedBy: 'user_mom',
        imageUrl:
            'https://images.unsplash.com/photo-1546470427-0d4db154ceb8?w=200&h=200&fit=crop',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now(),
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Artisan Whole Milk',
        category: 'Dairy',
        quantity: 1,
        maxQuantity: 3,
        unit: 'liters',
        location: 'Refrigerator',
        expireDate: DateTime.now().add(const Duration(days: 2)),
        lowStockThreshold: 1,
        status: 'opened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=200&h=200&fit=crop',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now(),
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Sourdough Starter',
        category: 'Food',
        quantity: 1,
        maxQuantity: 2,
        unit: 'jars',
        location: 'Refrigerator',
        expireDate: DateTime.now().add(const Duration(days: 5)),
        lowStockThreshold: 1,
        status: 'opened',
        addedBy: 'user_james',
        imageUrl:
            'https://images.unsplash.com/photo-1585478259715-876acc5be8eb?w=200&h=200&fit=crop',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now(),
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Maldon Sea Salt',
        category: 'Spices',
        quantity: 2,
        maxQuantity: 2,
        unit: 'boxes',
        location: 'Spice Rack',
        expireDate: DateTime.now().add(const Duration(days: 365)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=200&h=200&fit=crop',
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        updatedAt: DateTime.now(),
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Ibuprofen',
        brand: 'Advil',
        category: 'Medicine',
        quantity: 12,
        maxQuantity: 30,
        unit: 'tablets',
        location: 'Medicine Cabinet',
        expireDate: DateTime.now().add(const Duration(days: 180)),
        lowStockThreshold: 10,
        status: 'unopened',
        addedBy: 'user_mom',
        imageUrl:
            'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=200&h=200&fit=crop',
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
        updatedAt: DateTime.now(),
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Fresh Raspberries',
        category: 'Food',
        quantity: 1,
        maxQuantity: 2,
        unit: 'packs',
        location: 'Refrigerator',
        expireDate: DateTime.now().subtract(const Duration(days: 1)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1577069861033-55d04cec4ef5?w=200&h=200&fit=crop',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now(),
      ),
    ];

    for (final item in mockItems) {
      await _box.put(item.itemId, item);
    }
  }
}
