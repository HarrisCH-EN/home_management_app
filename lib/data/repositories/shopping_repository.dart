import 'dart:convert';

import 'package:home_management_app/data/models/shopping_list_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShoppingRepository {
  static const String _shoppingListKey = 'shopping_list_items';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  List<ShoppingListItem> getAll() {
    final raw = _prefs.getStringList(_shoppingListKey) ?? const [];
    final items = <ShoppingListItem>[];

    for (final entry in raw) {
      try {
        final decoded = jsonDecode(entry);
        if (decoded is Map<String, dynamic>) {
          items.add(ShoppingListItem.fromJson(decoded));
        }
      } catch (_) {
        continue;
      }
    }

    return items;
  }

  Future<void> saveAll(List<ShoppingListItem> items) async {
    final encoded = items
        .map((item) => jsonEncode(item.toJson()))
        .toList();
    await _prefs.setStringList(_shoppingListKey, encoded);
  }
}
