class ShoppingListItem {
  final String listId;
  final String familyId;
  final String itemName;
  final int quantity;
  final String addedBy;
  final bool purchased;
  final String purchasedBy;
  final DateTime createdAt;

  const ShoppingListItem({
    required this.listId,
    required this.familyId,
    required this.itemName,
    required this.quantity,
    required this.addedBy,
    this.purchased = false,
    this.purchasedBy = '',
    required this.createdAt,
  });

  ShoppingListItem copyWith({
    String? listId,
    String? familyId,
    String? itemName,
    int? quantity,
    String? addedBy,
    bool? purchased,
    String? purchasedBy,
    DateTime? createdAt,
  }) {
    return ShoppingListItem(
      listId: listId ?? this.listId,
      familyId: familyId ?? this.familyId,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      addedBy: addedBy ?? this.addedBy,
      purchased: purchased ?? this.purchased,
      purchasedBy: purchasedBy ?? this.purchasedBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'list_id': listId,
      'family_id': familyId,
      'item_name': itemName,
      'quantity': quantity,
      'added_by': addedBy,
      'purchased': purchased,
      'purchased_by': purchasedBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ShoppingListItem.fromJson(Map<String, dynamic> json) {
    return ShoppingListItem(
      listId: json['list_id'] as String,
      familyId: json['family_id'] as String,
      itemName: json['item_name'] as String,
      quantity: json['quantity'] as int,
      addedBy: json['added_by'] as String,
      purchased: json['purchased'] ?? false,
      purchasedBy: json['purchased_by'] ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
