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

    final now = DateTime.now();
    final mockItems = [
      // ═══ Food (6) ═══
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Wildflower Honey',
        brand: 'Heirloom Pantry',
        category: 'Food',
        quantity: 2,
        maxQuantity: 5,
        unit: 'jars',
        location: 'Pantry',
        expireDate: now.add(const Duration(days: 3)),
        lowStockThreshold: 2,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now,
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
        location: 'Pantry',
        expireDate: now.add(const Duration(days: 120)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_james',
        imageUrl:
            'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Sourdough Bread',
        brand: 'Local Bakery',
        category: 'Food',
        quantity: 1,
        maxQuantity: 3,
        unit: 'loaves',
        location: 'Kitchen',
        expireDate: now.add(const Duration(days: 2)),
        lowStockThreshold: 1,
        status: 'opened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Basmati Rice',
        brand: 'Royal India',
        category: 'Food',
        quantity: 3,
        maxQuantity: 5,
        unit: 'kg',
        location: 'Pantry',
        expireDate: now.add(const Duration(days: 365)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_james',
        imageUrl:
            'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Dark Chocolate',
        brand: 'Lindt 85%',
        category: 'Food',
        quantity: 6,
        maxQuantity: 8,
        unit: 'bars',
        location: 'Pantry',
        expireDate: now.add(const Duration(days: 180)),
        lowStockThreshold: 2,
        status: 'unopened',
        addedBy: 'user_margaret',
        imageUrl:
            'https://images.unsplash.com/photo-1606312619070-d48b4c652a52?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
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
        expireDate: now.subtract(const Duration(days: 1)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1577069861033-55d04cec4ef5?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now,
      ),

      // ═══ Dairy (3) ═══
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Whole Milk',
        brand: 'Organic Valley',
        category: 'Dairy',
        quantity: 1,
        maxQuantity: 3,
        unit: 'liters',
        location: 'Refrigerator',
        expireDate: now.add(const Duration(days: 5)),
        lowStockThreshold: 1,
        status: 'opened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Greek Yogurt',
        brand: 'Fage',
        category: 'Dairy',
        quantity: 4,
        maxQuantity: 6,
        unit: 'cups',
        location: 'Refrigerator',
        expireDate: now.add(const Duration(days: 10)),
        lowStockThreshold: 2,
        status: 'unopened',
        addedBy: 'user_margaret',
        imageUrl:
            'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Aged Cheddar',
        brand: 'Cabot',
        category: 'Dairy',
        quantity: 0,
        maxQuantity: 2,
        unit: 'blocks',
        location: 'Refrigerator',
        expireDate: now.add(const Duration(days: 60)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_james',
        imageUrl:
            'https://images.unsplash.com/photo-1618164436241-4473940d1f5c?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now,
      ),

      // ═══ Medicine (3) ═══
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
        expireDate: now.add(const Duration(days: 180)),
        lowStockThreshold: 10,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 90)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Vitamin D3',
        brand: 'Nature Made',
        category: 'Medicine',
        quantity: 50,
        maxQuantity: 100,
        unit: 'tablets',
        location: 'Medicine Cabinet',
        expireDate: now.add(const Duration(days: 400)),
        lowStockThreshold: 20,
        status: 'unopened',
        addedBy: 'user_james',
        imageUrl:
            'https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 120)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Band-Aids',
        brand: 'Johnson & Johnson',
        category: 'Medicine',
        quantity: 5,
        maxQuantity: 20,
        unit: 'pieces',
        location: 'Medicine Cabinet',
        expireDate: now.add(const Duration(days: 730)),
        lowStockThreshold: 8,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1603398938378-e54eab446dde?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now,
      ),

      // ═══ Household (4) ═══
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Dish Soap',
        brand: 'Dawn',
        category: 'Household',
        quantity: 2,
        maxQuantity: 3,
        unit: 'bottles',
        location: 'Kitchen',
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1585421514738-01798e348b17?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 25)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Laundry Detergent',
        brand: 'Tide',
        category: 'Household',
        quantity: 1,
        maxQuantity: 2,
        unit: 'bottles',
        location: 'Laundry Room',
        lowStockThreshold: 1,
        status: 'opened',
        addedBy: 'user_margaret',
        imageUrl:
            'https://images.unsplash.com/photo-1582735689369-4fe89db7114c?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 40)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Paper Towels',
        brand: 'Bounty',
        category: 'Household',
        quantity: 3,
        maxQuantity: 6,
        unit: 'rolls',
        location: 'Storage Room',
        lowStockThreshold: 2,
        status: 'unopened',
        addedBy: 'user_james',
        imageUrl:
            'https://images.unsplash.com/photo-1631871245172-f492ddd7ad93?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 18)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Hand Sanitizer',
        brand: 'Purell',
        category: 'Household',
        quantity: 0,
        maxQuantity: 3,
        unit: 'bottles',
        location: 'Bathroom',
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1584483766114-2cea6facdf57?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 50)),
        updatedAt: now,
      ),

      // ═══ Pet (2) ═══
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Cat Food',
        brand: 'Royal Canin',
        category: 'Pet',
        quantity: 3,
        maxQuantity: 6,
        unit: 'cans',
        location: 'Pantry',
        expireDate: now.add(const Duration(days: 90)),
        lowStockThreshold: 2,
        status: 'unopened',
        addedBy: 'user_margaret',
        imageUrl:
            'https://images.unsplash.com/photo-1589924691995-400dc9ecc119?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Cat Litter',
        brand: 'Fresh Step',
        category: 'Pet',
        quantity: 1,
        maxQuantity: 2,
        unit: 'bags',
        location: 'Garage',
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_james',
        imageUrl:
            'https://images.unsplash.com/photo-1623387641168-d9803ddd3f35?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 22)),
        updatedAt: now,
      ),

      // ═══ Spices (3) ═══
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Maldon Sea Salt',
        category: 'Spices',
        quantity: 2,
        maxQuantity: 2,
        unit: 'boxes',
        location: 'Kitchen',
        expireDate: now.add(const Duration(days: 730)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Black Pepper',
        brand: 'McCormick',
        category: 'Spices',
        quantity: 1,
        maxQuantity: 2,
        unit: 'jars',
        location: 'Kitchen',
        expireDate: now.add(const Duration(days: 300)),
        lowStockThreshold: 1,
        status: 'opened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1599909533601-aa83c4103998?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 35)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Cinnamon Sticks',
        brand: 'Simply Organic',
        category: 'Spices',
        quantity: 0,
        maxQuantity: 1,
        unit: 'jars',
        location: 'Pantry',
        expireDate: now.add(const Duration(days: 500)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_margaret',
        imageUrl:
            'https://images.unsplash.com/photo-1605218427368-35b0c531d5a7?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 80)),
        updatedAt: now,
      ),

      // ═══ Beverages (3) ═══
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Earl Grey Tea',
        brand: 'Twinings',
        category: 'Beverages',
        quantity: 20,
        maxQuantity: 40,
        unit: 'bags',
        location: 'Pantry',
        expireDate: now.add(const Duration(days: 365)),
        lowStockThreshold: 10,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1558160074-4d7d8bdf4256?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 55)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Sparkling Water',
        brand: 'San Pellegrino',
        category: 'Beverages',
        quantity: 8,
        maxQuantity: 12,
        unit: 'bottles',
        location: 'Pantry',
        expireDate: now.add(const Duration(days: 180)),
        lowStockThreshold: 4,
        status: 'unopened',
        addedBy: 'user_james',
        imageUrl:
            'https://images.unsplash.com/photo-1523362628745-0c100150b504?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Orange Juice',
        brand: 'Tropicana',
        category: 'Beverages',
        quantity: 1,
        maxQuantity: 2,
        unit: 'liters',
        location: 'Refrigerator',
        expireDate: now.add(const Duration(days: 4)),
        lowStockThreshold: 1,
        status: 'opened',
        addedBy: 'user_margaret',
        imageUrl:
            'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now,
      ),

      // ═══ Clothing (3) ═══
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Wool Scarf',
        brand: 'Burberry',
        category: 'Clothing',
        quantity: 2,
        maxQuantity: 2,
        unit: 'pieces',
        location: 'Bedroom',
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_margaret',
        imageUrl:
            'https://images.unsplash.com/photo-1520903920243-00d872a2d1c9?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 200)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Running Shoes',
        brand: 'Nike Air',
        category: 'Clothing',
        quantity: 1,
        maxQuantity: 1,
        unit: 'pairs',
        location: 'Bedroom',
        lowStockThreshold: 0,
        status: 'in_use',
        addedBy: 'user_james',
        imageUrl:
            'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 150)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Winter Jacket',
        brand: 'The North Face',
        category: 'Clothing',
        quantity: 0,
        maxQuantity: 1,
        unit: 'pieces',
        location: 'Bedroom',
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1544923246-77307dd270b7?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 300)),
        updatedAt: now,
      ),

      // ═══ Cosmetics (3) ═══
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Sunscreen SPF50',
        brand: 'La Roche-Posay',
        category: 'Cosmetics',
        quantity: 2,
        maxQuantity: 3,
        unit: 'bottles',
        location: 'Bathroom',
        expireDate: now.add(const Duration(days: 365)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_margaret',
        imageUrl:
            'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Shampoo',
        brand: 'Head & Shoulders',
        category: 'Cosmetics',
        quantity: 1,
        maxQuantity: 2,
        unit: 'bottles',
        location: 'Bathroom',
        lowStockThreshold: 1,
        status: 'opened',
        addedBy: 'user_eleanor',
        imageUrl:
            'https://images.unsplash.com/photo-1631729371254-42c2892f0e6e?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
      Item(
        itemId: _uuid.v4(),
        familyId: 'family_vance',
        name: 'Toothpaste',
        brand: 'Colgate',
        category: 'Cosmetics',
        quantity: 3,
        maxQuantity: 4,
        unit: 'tubes',
        location: 'Bathroom',
        expireDate: now.add(const Duration(days: 540)),
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_james',
        imageUrl:
            'https://images.unsplash.com/photo-1559674398-e31d0f3303b3?w=400&h=400&fit=crop',
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now,
      ),
    ];

    for (final item in mockItems) {
      await _box.put(item.itemId, item);
    }
  }
}
