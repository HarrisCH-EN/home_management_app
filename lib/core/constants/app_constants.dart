class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String inventory = '/inventory';
  static const String itemDetail = '/item/:itemId';
  static const String explore = '/explore';
  static const String shopping = '/shopping';
  static const String profile = '/profile';
  static const String addItem = '/add-item';
  static const String editItem = '/edit-item/:itemId';
  static const String statistics = '/statistics';
  static const String storagePresets = '/storage-presets';
  static const String search = '/search';
}

class SubCategory {
  final String key;
  final String labelZh;
  final String labelEn;

  const SubCategory({
    required this.key,
    required this.labelZh,
    required this.labelEn,
  });
}

class CategoryGroup {
  final String key;
  final String labelZh;
  final String labelEn;
  final List<SubCategory> children;

  const CategoryGroup({
    required this.key,
    required this.labelZh,
    required this.labelEn,
    required this.children,
  });

  /// All sub-category keys across all groups
  static List<String> get allKeys =>
      categoryGroups.expand((g) => g.children.map((c) => c.key)).toList();

  /// Find sub-category by key
  static SubCategory? findByKey(String key) {
    for (final g in categoryGroups) {
      for (final c in g.children) {
        if (c.key == key) return c;
      }
    }
    return null;
  }

  /// Get parent group key for a sub-category key
  static String? parentKeyOf(String key) {
    for (final g in categoryGroups) {
      for (final c in g.children) {
        if (c.key == key) return g.key;
      }
    }
    return null;
  }
}

const categoryGroups = [
  CategoryGroup(
    key: 'Food',
    labelZh: '食品',
    labelEn: 'Food',
    children: [
      SubCategory(key: 'Food_Staple', labelZh: '主食', labelEn: 'Staple'),
      SubCategory(key: 'Food_Snack', labelZh: '零食', labelEn: 'Snack'),
      SubCategory(key: 'Food_Seasoning', labelZh: '调味品', labelEn: 'Seasoning'),
      SubCategory(key: 'Food_Canned', labelZh: '罐头/速食', labelEn: 'Canned/Fast'),
      SubCategory(key: 'Food_Produce', labelZh: '果蔬', labelEn: 'Produce'),
      SubCategory(
        key: 'Food_MeatDairy',
        labelZh: '肉/蛋/奶',
        labelEn: 'Meat/Dairy',
      ),
    ],
  ),
  CategoryGroup(
    key: 'Drinks',
    labelZh: '饮品',
    labelEn: 'Drinks',
    children: [
      SubCategory(
        key: 'Drink_TeaCoffee',
        labelZh: '茶/咖啡',
        labelEn: 'Tea/Coffee',
      ),
      SubCategory(key: 'Drink_Alcohol', labelZh: '酒水', labelEn: 'Alcohol'),
      SubCategory(key: 'Drink_Juice', labelZh: '果汁/饮料', labelEn: 'Juice/Drink'),
    ],
  ),
  CategoryGroup(
    key: 'Medicine',
    labelZh: '医药',
    labelEn: 'Medicine',
    children: [
      SubCategory(key: 'Medicine_Drug', labelZh: '药品', labelEn: 'Drug'),
      SubCategory(
        key: 'Medicine_Supplement',
        labelZh: '保健品',
        labelEn: 'Supplement',
      ),
      SubCategory(
        key: 'Medicine_FirstAid',
        labelZh: '急救用品',
        labelEn: 'First Aid',
      ),
    ],
  ),
  CategoryGroup(
    key: 'Home',
    labelZh: '家居',
    labelEn: 'Home',
    children: [
      SubCategory(key: 'Home_Cleaning', labelZh: '清洁用品', labelEn: 'Cleaning'),
      SubCategory(key: 'Home_Paper', labelZh: '纸品/日用', labelEn: 'Paper/Daily'),
      SubCategory(key: 'Home_Tools', labelZh: '工具/五金', labelEn: 'Tools'),
      SubCategory(key: 'Home_Kitchen', labelZh: '厨房用品', labelEn: 'Kitchenware'),
      SubCategory(key: 'Home_Electronics', labelZh: '家电/数码', labelEn: 'Electronics'),
      SubCategory(key: 'Home_Stationery', labelZh: '文具/办公', labelEn: 'Stationery'),
      SubCategory(key: 'Home_Storage', labelZh: '收纳/装饰', labelEn: 'Storage/Decor'),
    ],
  ),
  CategoryGroup(
    key: 'Pet',
    labelZh: '宠物',
    labelEn: 'Pet',
    children: [
      SubCategory(key: 'Pet_Food', labelZh: '宠物食品', labelEn: 'Pet Food'),
      SubCategory(key: 'Pet_Supply', labelZh: '宠物用品', labelEn: 'Pet Supply'),
    ],
  ),
  CategoryGroup(
    key: 'Care',
    labelZh: '个人护理',
    labelEn: 'Personal Care',
    children: [
      SubCategory(key: 'Care_Skincare', labelZh: '护肤/彩妆', labelEn: 'Skincare'),
      SubCategory(key: 'Care_Wash', labelZh: '洗护用品', labelEn: 'Wash'),
    ],
  ),
  CategoryGroup(
    key: 'Clothing',
    labelZh: '服饰',
    labelEn: 'Clothing',
    children: [
      SubCategory(key: 'Clothing_Garment', labelZh: '衣物', labelEn: 'Garment'),
      SubCategory(
        key: 'Clothing_Shoes',
        labelZh: '鞋类/配饰',
        labelEn: 'Shoes/Accessory',
      ),
    ],
  ),
];

class AppConstants {
  AppConstants._();

  static const String appName = 'The Heirloom Archive';
  static const String appVersion = '1.0.0';

  /// Flat list of all sub-category keys (for backward compatibility)
  static List<String> get defaultCategories =>
      categoryGroups.expand((g) => g.children.map((c) => c.key)).toList();

  static const List<String> defaultLocations = [
    'Kitchen',
    'Pantry',
    'Refrigerator',
    'Freezer',
    'Bathroom',
    'Medicine Cabinet',
    'Storage Room',
    'Garage',
    'Bedroom',
    'Living Room',
  ];

  static const List<String> defaultUnits = [
    'units',
    'jars',
    'bottles',
    'packs',
    'liters',
    'kg',
    'tablets',
    'bags',
    'boxes',
    'cans',
  ];

  static String defaultLocationForCategory(String categoryKey) {
    // Check specific subcategory first
    switch (categoryKey) {
      case 'Home_Kitchen':
        return 'Kitchen';
      case 'Home_Stationery':
        return 'Living Room';
      case 'Home_Electronics':
        return 'Living Room';
      case 'Home_Storage':
        return 'Living Room';
    }
    // Fallback to parent group
    final parentKey = CategoryGroup.parentKeyOf(categoryKey);
    switch (parentKey) {
      case 'Food':
        return 'Pantry';
      case 'Drinks':
        return 'Pantry';
      case 'Medicine':
        return 'Medicine Cabinet';
      case 'Home':
        return 'Storage Room';
      case 'Pet':
        return 'Storage Room';
      case 'Care':
        return 'Bathroom';
      case 'Clothing':
        return 'Bedroom';
      default:
        return 'Kitchen';
    }
  }
}
