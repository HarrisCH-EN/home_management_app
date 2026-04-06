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
  static const String barcodeScan = '/barcode-scan';
  static const String voiceEntry = '/voice-entry';
  static const String statistics = '/statistics';
}

class AppConstants {
  AppConstants._();

  static const String appName = 'The Heirloom Archive';
  static const String appVersion = '1.0.0';

  static const List<String> defaultCategories = [
    'Food',
    'Dairy',
    'Medicine',
    'Household',
    'Pet',
    'Spices',
    'Beverages',
    'Clothing',
    'Cosmetics',
  ];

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
}
