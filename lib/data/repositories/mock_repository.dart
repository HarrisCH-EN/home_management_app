import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/models/shopping_list_item.dart';

class MockRepository {
  static const String _familyId = 'family_vance';

  List<Item> getItems() {
    return [];
  }

  List<ShoppingListItem> getShoppingList() {
    return [];
  }

  Map<String, String> getMemberNames() {
    return {
      'user_eleanor': 'Eleanor',
      'user_james': 'James',
      'user_mom': 'Mom',
      'user_dad': 'Dad',
    };
  }

  String getMemberName(String userId) {
    return getMemberNames()[userId] ?? 'Unknown';
  }
}
