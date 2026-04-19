import 'package:hive_flutter/hive_flutter.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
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

  Item? findByBarcode(String barcode) {
    if (barcode.isEmpty) return null;
    for (final item in _box.values) {
      if (item.barcode == barcode) return item;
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
    await clearAll();
    final now = DateTime.now();
    int idx = 0;

    Future<void> seed({
      required String name,
      String brand = '',
      required String category,
      required int qty,
      required int max,
      String unit = 'units',
      DateTime? produceDate,
      DateTime? expireDate,
      int threshold = 1,
      String status = 'unopened',
      String? notes,
      double? price,
      int daysAgo = 30,
    }) async {
      idx++;
      final created = now.subtract(Duration(days: daysAgo));
      await addItem(Item(
        itemId: 'seed_$idx',
        familyId: 'mock_family',
        name: name,
        brand: brand,
        category: category,
        quantity: qty,
        maxQuantity: max,
        unit: unit,
        location: AppConstants.defaultLocationForCategory(category),
        produceDate: produceDate,
        expireDate: expireDate,
        lowStockThreshold: threshold,
        status: status,
        addedBy: 'mock_user',
        ownerId: 'family',
        notes: notes,
        price: price,
        createdAt: created,
        updatedAt: created.add(const Duration(days: 1)),
      ));
    }

    // ── Food_Staple ──
    await seed(name: '五常大米', brand: '五常', category: 'Food_Staple', qty: 2, max: 5, unit: 'bags', price: 59.9, notes: '5kg装，东北产', daysAgo: 20, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 305)));
    await seed(name: '金龙鱼面粉', brand: '金龙鱼', category: 'Food_Staple', qty: 1, max: 3, unit: 'bags', price: 25.0, daysAgo: 45, produceDate: now.subtract(const Duration(days: 90)), expireDate: now.add(const Duration(days: 275)));
    await seed(name: '意大利面', brand: 'Barilla', category: 'Food_Staple', qty: 3, max: 6, unit: 'packs', price: 12.9, daysAgo: 15, produceDate: now.subtract(const Duration(days: 120)), expireDate: now.add(const Duration(days: 245)));
    await seed(name: '糯米', category: 'Food_Staple', qty: 1, max: 2, unit: 'bags', price: 15.8, threshold: 1, daysAgo: 50, produceDate: now.subtract(const Duration(days: 80)), expireDate: now.add(const Duration(days: 285)));
    await seed(name: '燕麦片', brand: '桂格', category: 'Food_Staple', qty: 1, max: 4, unit: 'boxes', price: 32.0, status: 'opened', daysAgo: 10, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 150)));

    // ── Food_Snack ──
    await seed(name: '乐事薯片原味', brand: '乐事', category: 'Food_Snack', qty: 2, max: 6, unit: 'bags', price: 9.9, daysAgo: 5, produceDate: now.subtract(const Duration(days: 15)), expireDate: now.add(const Duration(days: 165)));
    await seed(name: '奥利奥饼干', brand: '奥利奥', category: 'Food_Snack', qty: 1, max: 4, unit: 'packs', price: 14.9, status: 'opened', daysAgo: 20, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 3)), notes: '快过期了');
    await seed(name: '三只松鼠瓜子', brand: '三只松鼠', category: 'Food_Snack', qty: 3, max: 6, unit: 'bags', price: 19.9, daysAgo: 8, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 150)));
    await seed(name: '百草味牛肉干', brand: '百草味', category: 'Food_Snack', qty: 1, max: 3, unit: 'bags', price: 29.9, threshold: 1, daysAgo: 25, produceDate: now.subtract(const Duration(days: 50)), expireDate: now.subtract(const Duration(days: 5)), notes: '已过期');
    await seed(name: '旺旺雪饼', brand: '旺旺', category: 'Food_Snack', qty: 4, max: 8, unit: 'packs', price: 11.5, daysAgo: 3, produceDate: now.subtract(const Duration(days: 10)), expireDate: now.add(const Duration(days: 170)));
    await seed(name: '德芙丝滑牛奶巧克力', brand: '德芙', category: 'Food_Snack', qty: 1, max: 3, unit: 'boxes', price: 39.9, daysAgo: 12, produceDate: now.subtract(const Duration(days: 40)), expireDate: now.add(const Duration(days: 320)));

    // ── Food_Seasoning ──
    await seed(name: '海天酱油', brand: '海天', category: 'Food_Seasoning', qty: 1, max: 3, unit: 'bottles', price: 12.8, status: 'opened', daysAgo: 40, produceDate: now.subtract(const Duration(days: 90)), expireDate: now.add(const Duration(days: 275)));
    await seed(name: '太太乐鸡精', brand: '太太乐', category: 'Food_Seasoning', qty: 1, max: 2, unit: 'bags', price: 8.5, threshold: 1, daysAgo: 30, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 305)));
    await seed(name: '李锦记蚝油', brand: '李锦记', category: 'Food_Seasoning', qty: 2, max: 3, unit: 'bottles', price: 15.9, daysAgo: 15, produceDate: now.subtract(const Duration(days: 45)), expireDate: now.add(const Duration(days: 320)));
    await seed(name: '十三香', brand: '王守义', category: 'Food_Seasoning', qty: 1, max: 2, unit: 'boxes', price: 5.5, daysAgo: 55, produceDate: now.subtract(const Duration(days: 100)), expireDate: now.add(const Duration(days: 265)));
    await seed(name: '白砂糖', category: 'Food_Seasoning', qty: 1, max: 2, unit: 'bags', price: 7.9, status: 'opened', daysAgo: 35, produceDate: now.subtract(const Duration(days: 80)), expireDate: now.add(const Duration(days: 285)));
    await seed(name: '恒顺香醋', brand: '恒顺', category: 'Food_Seasoning', qty: 1, max: 2, unit: 'bottles', price: 10.5, daysAgo: 60, produceDate: now.subtract(const Duration(days: 120)), expireDate: now.add(const Duration(days: 2)), notes: '即将过期');

    // ── Food_Canned ──
    await seed(name: '梅林午餐肉', brand: '梅林', category: 'Food_Canned', qty: 3, max: 6, unit: 'cans', price: 18.9, daysAgo: 10, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 670)));
    await seed(name: '康师傅红烧牛肉面', brand: '康师傅', category: 'Food_Canned', qty: 5, max: 10, unit: 'packs', price: 4.5, daysAgo: 7, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 150)));
    await seed(name: '统一老坛酸菜面', brand: '统一', category: 'Food_Canned', qty: 2, max: 10, unit: 'packs', price: 4.0, threshold: 3, daysAgo: 20, produceDate: now.subtract(const Duration(days: 50)), expireDate: now.add(const Duration(days: 130)));
    await seed(name: '鹰金钱豆豉鲮鱼', brand: '鹰金钱', category: 'Food_Canned', qty: 2, max: 4, unit: 'cans', price: 12.5, daysAgo: 30, produceDate: now.subtract(const Duration(days: 90)), expireDate: now.add(const Duration(days: 640)));
    await seed(name: '自嗨锅自热米饭', brand: '自嗨锅', category: 'Food_Canned', qty: 4, max: 8, unit: 'boxes', price: 22.0, daysAgo: 5, produceDate: now.subtract(const Duration(days: 20)), expireDate: now.add(const Duration(days: 160)));

    // ── Food_Produce ──
    await seed(name: '红富士苹果', category: 'Food_Produce', qty: 5, max: 10, unit: 'units', price: 3.5, daysAgo: 2, produceDate: now.subtract(const Duration(days: 5)), expireDate: now.add(const Duration(days: 12)), notes: '山东烟台产');
    await seed(name: '香蕉', category: 'Food_Produce', qty: 1, max: 6, unit: 'units', price: 2.0, threshold: 2, daysAgo: 3, produceDate: now.subtract(const Duration(days: 4)), expireDate: now.add(const Duration(days: 4)));
    await seed(name: '西兰花', category: 'Food_Produce', qty: 2, max: 4, unit: 'units', price: 6.8, daysAgo: 1, produceDate: now.subtract(const Duration(days: 2)), expireDate: now.add(const Duration(days: 5)));
    await seed(name: '胡萝卜', category: 'Food_Produce', qty: 3, max: 6, unit: 'units', price: 1.5, daysAgo: 4, produceDate: now.subtract(const Duration(days: 5)), expireDate: now.add(const Duration(days: 10)));
    await seed(name: '小番茄', category: 'Food_Produce', qty: 1, max: 3, unit: 'boxes', price: 12.9, daysAgo: 2, produceDate: now.subtract(const Duration(days: 3)), expireDate: now.subtract(const Duration(days: 1)), notes: '已过期');
    await seed(name: '生菜', category: 'Food_Produce', qty: 1, max: 3, unit: 'units', price: 3.5, daysAgo: 1, produceDate: now.subtract(const Duration(days: 1)), expireDate: now.add(const Duration(days: 3)));

    // ── Food_MeatDairy ──
    await seed(name: '蒙牛纯牛奶', brand: '蒙牛', category: 'Food_MeatDairy', qty: 6, max: 12, unit: 'boxes', price: 4.5, daysAgo: 5, produceDate: now.subtract(const Duration(days: 10)), expireDate: now.add(const Duration(days: 170)), notes: '常温250ml');
    await seed(name: '光明酸奶', brand: '光明', category: 'Food_MeatDairy', qty: 2, max: 8, unit: 'bottles', price: 5.8, threshold: 3, status: 'opened', daysAgo: 3, produceDate: now.subtract(const Duration(days: 5)), expireDate: now.add(const Duration(days: 16)));
    await seed(name: '鸡蛋', category: 'Food_MeatDairy', qty: 8, max: 30, unit: 'units', price: 1.2, threshold: 5, daysAgo: 4, produceDate: now.subtract(const Duration(days: 5)), expireDate: now.add(const Duration(days: 25)));
    await seed(name: '猪五花肉', category: 'Food_MeatDairy', qty: 1, max: 3, unit: 'kg', price: 28.0, daysAgo: 1, produceDate: now.subtract(const Duration(days: 1)), expireDate: now.add(const Duration(days: 2)), notes: '冷冻保存');
    await seed(name: '三文鱼', category: 'Food_MeatDairy', qty: 1, max: 2, unit: 'packs', price: 59.9, daysAgo: 2, produceDate: now.subtract(const Duration(days: 2)), expireDate: now.subtract(const Duration(days: 1)), notes: '挪威进口，已过期');
    await seed(name: '安佳黄油', brand: '安佳', category: 'Food_MeatDairy', qty: 1, max: 2, unit: 'boxes', price: 35.0, status: 'opened', daysAgo: 15, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 120)), notes: '新西兰进口');

    // ── Drink_TeaCoffee ──
    await seed(name: '西湖龙井', category: 'Drink_TeaCoffee', qty: 1, max: 3, unit: 'boxes', price: 128.0, daysAgo: 30, produceDate: now.subtract(const Duration(days: 90)), expireDate: now.add(const Duration(days: 455)), notes: '2025年明前茶');
    await seed(name: '雀巢速溶咖啡', brand: '雀巢', category: 'Drink_TeaCoffee', qty: 8, max: 30, unit: 'packs', price: 1.5, threshold: 5, status: 'opened', daysAgo: 20, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 305)));
    await seed(name: '立顿红茶', brand: '立顿', category: 'Drink_TeaCoffee', qty: 12, max: 25, unit: 'bags', price: 0.8, daysAgo: 10, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 335)));
    await seed(name: '铁观音', category: 'Drink_TeaCoffee', qty: 1, max: 2, unit: 'boxes', price: 88.0, daysAgo: 45, produceDate: now.subtract(const Duration(days: 100)), expireDate: now.add(const Duration(days: 265)), notes: '福建安溪产');
    await seed(name: '星巴克咖啡豆', brand: '星巴克', category: 'Drink_TeaCoffee', qty: 1, max: 2, unit: 'bags', price: 95.0, status: 'opened', daysAgo: 14, produceDate: now.subtract(const Duration(days: 45)), expireDate: now.add(const Duration(days: 135)));

    // ── Drink_Alcohol ──
    await seed(name: '青岛啤酒', brand: '青岛', category: 'Drink_Alcohol', qty: 6, max: 24, unit: 'cans', price: 4.5, daysAgo: 7, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 335)));
    await seed(name: '张裕干红葡萄酒', brand: '张裕', category: 'Drink_Alcohol', qty: 2, max: 6, unit: 'bottles', price: 89.0, daysAgo: 60, produceDate: now.subtract(const Duration(days: 365)), expireDate: now.add(const Duration(days: 1460)), notes: '解百纳，2022年份');
    await seed(name: '百威啤酒', brand: '百威', category: 'Drink_Alcohol', qty: 4, max: 12, unit: 'cans', price: 5.5, daysAgo: 10, produceDate: now.subtract(const Duration(days: 40)), expireDate: now.add(const Duration(days: 325)));
    await seed(name: '牛栏山二锅头', brand: '牛栏山', category: 'Drink_Alcohol', qty: 1, max: 3, unit: 'bottles', price: 18.0, daysAgo: 50);
    await seed(name: '茅台飞天', brand: '茅台', category: 'Drink_Alcohol', qty: 1, max: 2, unit: 'bottles', price: 2999.0, daysAgo: 120, notes: '2023年产，收藏');

    // ── Drink_Juice ──
    await seed(name: '汇源橙汁', brand: '汇源', category: 'Drink_Juice', qty: 2, max: 6, unit: 'bottles', price: 8.9, daysAgo: 8, produceDate: now.subtract(const Duration(days: 20)), expireDate: now.add(const Duration(days: 100)));
    await seed(name: '可口可乐', brand: '可口可乐', category: 'Drink_Juice', qty: 6, max: 24, unit: 'cans', price: 3.0, daysAgo: 3, produceDate: now.subtract(const Duration(days: 15)), expireDate: now.add(const Duration(days: 255)));
    await seed(name: '农夫山泉', brand: '农夫山泉', category: 'Drink_Juice', qty: 8, max: 24, unit: 'bottles', price: 2.0, daysAgo: 5, produceDate: now.subtract(const Duration(days: 10)), expireDate: now.add(const Duration(days: 355)));
    await seed(name: '元气森林气泡水', brand: '元气森林', category: 'Drink_Juice', qty: 3, max: 12, unit: 'bottles', price: 5.5, daysAgo: 6, produceDate: now.subtract(const Duration(days: 20)), expireDate: now.add(const Duration(days: 160)));
    await seed(name: '椰树椰汁', brand: '椰树', category: 'Drink_Juice', qty: 2, max: 6, unit: 'cans', price: 6.5, daysAgo: 12, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 6)), notes: '即将过期');

    // ── Medicine_Drug ──
    await seed(name: '布洛芬缓释胶囊', brand: '芬必得', category: 'Medicine_Drug', qty: 12, max: 24, unit: 'tablets', price: 0.8, daysAgo: 30, produceDate: now.subtract(const Duration(days: 90)), expireDate: now.add(const Duration(days: 640)));
    await seed(name: '阿莫西林胶囊', brand: '阿莫仙', category: 'Medicine_Drug', qty: 6, max: 24, unit: 'tablets', price: 0.5, daysAgo: 60, produceDate: now.subtract(const Duration(days: 180)), expireDate: now.add(const Duration(days: 185)));
    await seed(name: '感康复方氨酚烷胺', brand: '感康', category: 'Medicine_Drug', qty: 8, max: 12, unit: 'tablets', price: 1.2, daysAgo: 20, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 670)));
    await seed(name: '藿香正气水', brand: '太极', category: 'Medicine_Drug', qty: 5, max: 10, unit: 'bottles', price: 2.5, daysAgo: 45, produceDate: now.subtract(const Duration(days: 120)), expireDate: now.subtract(const Duration(days: 3)), notes: '已过期');
    await seed(name: '创可贴', brand: '云南白药', category: 'Medicine_Drug', qty: 15, max: 30, unit: 'units', price: 0.5, daysAgo: 10, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 700)));

    // ── Medicine_Supplement ──
    await seed(name: '维生素C片', brand: '汤臣倍健', category: 'Medicine_Supplement', qty: 30, max: 60, unit: 'tablets', price: 0.3, status: 'opened', daysAgo: 15, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 670)));
    await seed(name: '善存多维片', brand: '善存', category: 'Medicine_Supplement', qty: 20, max: 60, unit: 'tablets', price: 0.5, status: 'opened', daysAgo: 30, produceDate: now.subtract(const Duration(days: 90)), expireDate: now.add(const Duration(days: 640)));
    await seed(name: '钙尔奇D', brand: '钙尔奇', category: 'Medicine_Supplement', qty: 45, max: 60, unit: 'tablets', price: 0.6, daysAgo: 20, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 670)));
    await seed(name: '鱼油胶囊', brand: 'Swisse', category: 'Medicine_Supplement', qty: 10, max: 90, unit: 'tablets', price: 0.8, threshold: 15, status: 'opened', daysAgo: 40, produceDate: now.subtract(const Duration(days: 120)), expireDate: now.add(const Duration(days: 610)), notes: '澳洲进口');
    await seed(name: '褪黑素片', brand: '汤臣倍健', category: 'Medicine_Supplement', qty: 25, max: 30, unit: 'tablets', price: 0.9, daysAgo: 10, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 700)));

    // ── Medicine_FirstAid ──
    await seed(name: '碘伏消毒液', brand: '海氏海诺', category: 'Medicine_FirstAid', qty: 1, max: 2, unit: 'bottles', price: 9.9, daysAgo: 60, produceDate: now.subtract(const Duration(days: 120)), expireDate: now.add(const Duration(days: 610)));
    await seed(name: '医用棉签', category: 'Medicine_FirstAid', qty: 50, max: 100, unit: 'units', price: 0.05, daysAgo: 30, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 670)));
    await seed(name: '邦迪创口贴', brand: '邦迪', category: 'Medicine_FirstAid', qty: 1, max: 20, unit: 'units', price: 0.3, threshold: 5, daysAgo: 90, produceDate: now.subtract(const Duration(days: 180)), expireDate: now.add(const Duration(days: 550)));
    await seed(name: '纱布绷带', category: 'Medicine_FirstAid', qty: 2, max: 5, unit: 'units', price: 3.5, daysAgo: 45, produceDate: now.subtract(const Duration(days: 90)), expireDate: now.add(const Duration(days: 640)));
    await seed(name: '退热贴', brand: '小林', category: 'Medicine_FirstAid', qty: 3, max: 6, unit: 'packs', price: 8.0, daysAgo: 20, produceDate: now.subtract(const Duration(days: 50)), expireDate: now.add(const Duration(days: 5)), notes: '儿童款，即将过期');

    // ── Home_Cleaning ──
    await seed(name: '蓝月亮洗衣液', brand: '蓝月亮', category: 'Home_Cleaning', qty: 1, max: 3, unit: 'bottles', price: 39.9, status: 'opened', daysAgo: 25);
    await seed(name: '威猛先生厨房清洁剂', brand: '威猛先生', category: 'Home_Cleaning', qty: 1, max: 2, unit: 'bottles', price: 15.9, status: 'opened', daysAgo: 30);
    await seed(name: '拖把', category: 'Home_Cleaning', qty: 1, max: 2, unit: 'units', price: 45.0, daysAgo: 180);
    await seed(name: '垃圾袋', brand: '美丽雅', category: 'Home_Cleaning', qty: 2, max: 10, unit: 'packs', price: 5.9, threshold: 3, daysAgo: 15);
    await seed(name: '洗碗海绵', brand: '3M', category: 'Home_Cleaning', qty: 1, max: 6, unit: 'packs', price: 8.5, threshold: 2, daysAgo: 20);

    // ── Home_Paper ──
    await seed(name: '维达卷纸', brand: '维达', category: 'Home_Paper', qty: 12, max: 24, unit: 'units', price: 2.5, daysAgo: 10);
    await seed(name: '舒洁抽纸', brand: '舒洁', category: 'Home_Paper', qty: 3, max: 12, unit: 'packs', price: 4.5, threshold: 3, daysAgo: 15);
    await seed(name: '保鲜膜', brand: '妙洁', category: 'Home_Paper', qty: 1, max: 3, unit: 'units', price: 12.9, status: 'opened', daysAgo: 20);
    await seed(name: '锡纸', brand: '展艺', category: 'Home_Paper', qty: 1, max: 2, unit: 'units', price: 9.9, daysAgo: 30);
    await seed(name: '密封袋', brand: '妙洁', category: 'Home_Paper', qty: 1, max: 5, unit: 'boxes', price: 8.5, threshold: 2, daysAgo: 25);

    // ── Home_Tools ──
    await seed(name: '螺丝刀套装', brand: '世达', category: 'Home_Tools', qty: 1, max: 1, unit: 'units', price: 69.0, daysAgo: 200, notes: '12件套');
    await seed(name: '电工胶带', brand: '德力西', category: 'Home_Tools', qty: 2, max: 5, unit: 'units', price: 3.5, daysAgo: 90);
    await seed(name: '卷尺5米', brand: '史丹利', category: 'Home_Tools', qty: 1, max: 2, unit: 'units', price: 25.0, daysAgo: 150);
    await seed(name: '美工刀', category: 'Home_Tools', qty: 1, max: 3, unit: 'units', price: 8.0, daysAgo: 120);
    await seed(name: '活动扳手', brand: '世达', category: 'Home_Tools', qty: 1, max: 2, unit: 'units', price: 35.0, daysAgo: 200);

    // ── Home_Kitchen ──
    await seed(name: '不锈钢炒锅', brand: '苏泊尔', category: 'Home_Kitchen', qty: 1, max: 1, unit: 'units', price: 199.0, daysAgo: 365, notes: '32cm，不粘涂层');
    await seed(name: '玻璃保鲜盒套装', brand: '乐扣乐扣', category: 'Home_Kitchen', qty: 3, max: 6, unit: 'units', price: 29.0, daysAgo: 100);
    await seed(name: '十八子作菜刀', brand: '十八子作', category: 'Home_Kitchen', qty: 1, max: 2, unit: 'units', price: 89.0, daysAgo: 300);
    await seed(name: '竹砧板', category: 'Home_Kitchen', qty: 1, max: 2, unit: 'units', price: 39.0, daysAgo: 250);
    await seed(name: '象印保温杯', brand: '象印', category: 'Home_Kitchen', qty: 1, max: 2, unit: 'units', price: 158.0, daysAgo: 180, notes: '500ml不锈钢');

    // ── Home_Electronics ──
    await seed(name: '小米台灯', brand: '小米', category: 'Home_Electronics', qty: 1, max: 2, unit: 'units', price: 169.0, daysAgo: 120, notes: 'LED护眼灯');
    await seed(name: '公牛插排', brand: '公牛', category: 'Home_Electronics', qty: 2, max: 4, unit: 'units', price: 49.0, daysAgo: 200);
    await seed(name: '充电宝10000mAh', brand: '小米', category: 'Home_Electronics', qty: 1, max: 2, unit: 'units', price: 79.0, daysAgo: 90);
    await seed(name: 'USB-C数据线', brand: '绿联', category: 'Home_Electronics', qty: 2, max: 5, unit: 'units', price: 19.9, daysAgo: 30);
    await seed(name: '蓝牙耳机', brand: '漫步者', category: 'Home_Electronics', qty: 1, max: 1, unit: 'units', price: 199.0, daysAgo: 60, notes: '降噪款');

    // ── Home_Stationery ──
    await seed(name: '晨光中性笔', brand: '晨光', category: 'Home_Stationery', qty: 5, max: 12, unit: 'units', price: 2.0, daysAgo: 15);
    await seed(name: 'A4打印纸', brand: '得力', category: 'Home_Stationery', qty: 1, max: 5, unit: 'packs', price: 25.0, threshold: 2, daysAgo: 30, notes: '500张/包');
    await seed(name: '订书机', brand: '得力', category: 'Home_Stationery', qty: 1, max: 1, unit: 'units', price: 15.0, daysAgo: 200);
    await seed(name: '便利贴', brand: '3M', category: 'Home_Stationery', qty: 2, max: 6, unit: 'packs', price: 6.5, daysAgo: 20);
    await seed(name: '文件夹', brand: '得力', category: 'Home_Stationery', qty: 3, max: 10, unit: 'units', price: 5.0, daysAgo: 45);

    // ── Home_Storage ──
    await seed(name: '透明收纳箱', brand: '禧天龙', category: 'Home_Storage', qty: 3, max: 6, unit: 'units', price: 39.0, daysAgo: 100, notes: '60L带盖');
    await seed(name: '不锈钢衣架', category: 'Home_Storage', qty: 10, max: 30, unit: 'units', price: 3.0, daysAgo: 150);
    await seed(name: '鞋盒', brand: '禧天龙', category: 'Home_Storage', qty: 4, max: 12, unit: 'units', price: 12.0, daysAgo: 90);
    await seed(name: '真空压缩袋', brand: '太力', category: 'Home_Storage', qty: 2, max: 6, unit: 'packs', price: 15.0, daysAgo: 120, notes: '大号，换季衣物');
    await seed(name: '免打孔挂钩', brand: '3M', category: 'Home_Storage', qty: 5, max: 10, unit: 'units', price: 8.0, daysAgo: 60);

    // ── Pet_Food ──
    await seed(name: '皇家室内成猫粮', brand: '皇家', category: 'Pet_Food', qty: 1, max: 3, unit: 'bags', price: 189.0, status: 'opened', daysAgo: 10, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 490)), notes: '2kg装');
    await seed(name: '渴望六种鱼狗粮', brand: '渴望', category: 'Pet_Food', qty: 1, max: 2, unit: 'bags', price: 359.0, status: 'opened', daysAgo: 15, produceDate: now.subtract(const Duration(days: 90)), expireDate: now.add(const Duration(days: 275)), notes: '加拿大进口，6kg');
    await seed(name: '猫罐头金枪鱼味', brand: 'Fancy Feast', category: 'Pet_Food', qty: 6, max: 24, unit: 'cans', price: 8.5, threshold: 5, daysAgo: 5, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 700)));
    await seed(name: '狗零食鸡肉干', brand: '麦富迪', category: 'Pet_Food', qty: 1, max: 3, unit: 'bags', price: 25.0, status: 'opened', daysAgo: 8, produceDate: now.subtract(const Duration(days: 20)), expireDate: now.add(const Duration(days: 160)));
    await seed(name: 'CIAO猫条', brand: 'CIAO', category: 'Pet_Food', qty: 3, max: 20, unit: 'units', price: 3.5, threshold: 5, daysAgo: 3, produceDate: now.subtract(const Duration(days: 15)), expireDate: now.add(const Duration(days: 350)));

    // ── Pet_Supply ──
    await seed(name: '豆腐猫砂', brand: 'pidan', category: 'Pet_Supply', qty: 1, max: 4, unit: 'bags', price: 39.0, threshold: 2, daysAgo: 7, notes: '6L/袋');
    await seed(name: '不锈钢宠物碗', category: 'Pet_Supply', qty: 2, max: 2, unit: 'units', price: 25.0, daysAgo: 200);
    await seed(name: '牵引绳', brand: 'Flexi', category: 'Pet_Supply', qty: 1, max: 1, unit: 'units', price: 89.0, daysAgo: 180, notes: '5米自动伸缩');
    await seed(name: '猫抓板', brand: 'pidan', category: 'Pet_Supply', qty: 1, max: 3, unit: 'units', price: 29.0, daysAgo: 30, notes: '瓦楞纸款');
    await seed(name: '宠物针梳', category: 'Pet_Supply', qty: 1, max: 2, unit: 'units', price: 18.0, daysAgo: 150);

    // ── Care_Skincare ──
    await seed(name: '兰蔻小黑瓶精华', brand: '兰蔻', category: 'Care_Skincare', qty: 1, max: 1, unit: 'bottles', price: 780.0, status: 'opened', daysAgo: 30, produceDate: now.subtract(const Duration(days: 120)), expireDate: now.add(const Duration(days: 245)), notes: '50ml');
    await seed(name: '欧莱雅防晒霜', brand: '欧莱雅', category: 'Care_Skincare', qty: 1, max: 2, unit: 'bottles', price: 109.0, status: 'opened', daysAgo: 15, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 305)), notes: 'SPF50+ PA++++');
    await seed(name: '资生堂洗面奶', brand: '资生堂', category: 'Care_Skincare', qty: 1, max: 2, unit: 'units', price: 69.0, status: 'opened', daysAgo: 20, produceDate: now.subtract(const Duration(days: 90)), expireDate: now.add(const Duration(days: 275)));
    await seed(name: '补水面膜', brand: '春雨', category: 'Care_Skincare', qty: 2, max: 6, unit: 'boxes', price: 79.0, daysAgo: 10, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 335)), notes: '蜂蜜面膜，10片/盒');
    await seed(name: '凡士林润唇膏', brand: '凡士林', category: 'Care_Skincare', qty: 1, max: 3, unit: 'units', price: 19.9, status: 'opened', daysAgo: 45, produceDate: now.subtract(const Duration(days: 100)), expireDate: now.add(const Duration(days: 265)));

    // ── Care_Wash ──
    await seed(name: '海飞丝洗发水', brand: '海飞丝', category: 'Care_Wash', qty: 1, max: 2, unit: 'bottles', price: 49.9, status: 'opened', daysAgo: 20, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 670)));
    await seed(name: '舒肤佳沐浴露', brand: '舒肤佳', category: 'Care_Wash', qty: 1, max: 3, unit: 'bottles', price: 35.9, status: 'opened', daysAgo: 15, produceDate: now.subtract(const Duration(days: 45)), expireDate: now.add(const Duration(days: 685)));
    await seed(name: '高露洁牙膏', brand: '高露洁', category: 'Care_Wash', qty: 1, max: 3, unit: 'units', price: 15.9, threshold: 1, status: 'opened', daysAgo: 10, produceDate: now.subtract(const Duration(days: 30)), expireDate: now.add(const Duration(days: 700)));
    await seed(name: '牙刷', brand: '欧乐B', category: 'Care_Wash', qty: 2, max: 6, unit: 'units', price: 12.0, daysAgo: 30);
    await seed(name: '李施德林漱口水', brand: '李施德林', category: 'Care_Wash', qty: 1, max: 2, unit: 'bottles', price: 29.9, status: 'opened', daysAgo: 25, produceDate: now.subtract(const Duration(days: 60)), expireDate: now.add(const Duration(days: 305)));

    // ── Clothing_Garment ──
    await seed(name: '优衣库纯棉T恤', brand: '优衣库', category: 'Clothing_Garment', qty: 3, max: 6, unit: 'units', price: 79.0, daysAgo: 90, notes: '白色L码');
    await seed(name: '纯棉袜子', brand: '南极人', category: 'Clothing_Garment', qty: 5, max: 12, unit: 'units', price: 5.0, daysAgo: 60);
    await seed(name: '波司登羽绒服', brand: '波司登', category: 'Clothing_Garment', qty: 1, max: 1, unit: 'units', price: 899.0, daysAgo: 150, notes: '黑色中长款');
    await seed(name: 'Levi''s牛仔裤', brand: 'Levi''s', category: 'Clothing_Garment', qty: 2, max: 3, unit: 'units', price: 499.0, daysAgo: 120);
    await seed(name: '羊毛衫', brand: '鄂尔多斯', category: 'Clothing_Garment', qty: 1, max: 2, unit: 'units', price: 399.0, daysAgo: 180, notes: '驼色圆领');

    // ── Clothing_Shoes ──
    await seed(name: '耐克跑步鞋', brand: '耐克', category: 'Clothing_Shoes', qty: 1, max: 2, unit: 'units', price: 599.0, daysAgo: 100, notes: 'Air Zoom Pegasus 42码');
    await seed(name: '匡威帆布鞋', brand: '匡威', category: 'Clothing_Shoes', qty: 1, max: 2, unit: 'units', price: 399.0, daysAgo: 200, notes: '经典黑白款');
    await seed(name: '棒球帽', brand: 'New Era', category: 'Clothing_Shoes', qty: 1, max: 3, unit: 'units', price: 159.0, daysAgo: 80);
    await seed(name: '羊绒围巾', category: 'Clothing_Shoes', qty: 1, max: 2, unit: 'units', price: 129.0, daysAgo: 150, notes: '灰色，秋冬款');
    await seed(name: '真皮皮带', brand: '金利来', category: 'Clothing_Shoes', qty: 1, max: 2, unit: 'units', price: 199.0, daysAgo: 250);
  }
}
