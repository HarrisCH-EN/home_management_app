class Item {
  final String itemId;
  final String familyId;
  final String name;
  final String brand;
  final String category;
  final int quantity;
  final int maxQuantity;
  final String unit;
  final String location;
  final DateTime? produceDate;
  final DateTime? expireDate;
  final int lowStockThreshold;
  final String status;
  final String addedBy;
  final String ownerId;
  final String? imageUrl;
  final String? notes;
  final double? price;
  final String? barcode;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Item({
    required this.itemId,
    required this.familyId,
    required this.name,
    this.brand = '',
    required this.category,
    required this.quantity,
    required this.maxQuantity,
    this.unit = '',
    required this.location,
    this.produceDate,
    this.expireDate,
    this.lowStockThreshold = 1,
    this.status = 'unopened',
    required this.addedBy,
    this.ownerId = 'family',
    this.imageUrl,
    this.notes,
    this.price,
    this.barcode,
    required this.createdAt,
    required this.updatedAt,
  });

  Item copyWith({
    String? itemId,
    String? familyId,
    String? name,
    String? brand,
    String? category,
    int? quantity,
    int? maxQuantity,
    String? unit,
    String? location,
    DateTime? produceDate,
    DateTime? expireDate,
    int? lowStockThreshold,
    String? status,
    String? addedBy,
    String? ownerId,
    String? imageUrl,
    String? notes,
    double? price,
    String? barcode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Item(
      itemId: itemId ?? this.itemId,
      familyId: familyId ?? this.familyId,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      maxQuantity: maxQuantity ?? this.maxQuantity,
      unit: unit ?? this.unit,
      location: location ?? this.location,
      produceDate: produceDate ?? this.produceDate,
      expireDate: expireDate ?? this.expireDate,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      status: status ?? this.status,
      addedBy: addedBy ?? this.addedBy,
      ownerId: ownerId ?? this.ownerId,
      imageUrl: imageUrl ?? this.imageUrl,
      notes: notes ?? this.notes,
      price: price ?? this.price,
      barcode: barcode ?? this.barcode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  double get stockPercentage => maxQuantity > 0 ? quantity / maxQuantity : 0;

  bool get isLowStock => quantity <= lowStockThreshold;

  bool get isExpired {
    if (expireDate == null) return false;
    return DateTime.now().isAfter(expireDate!);
  }

  bool get isExpiringSoon {
    if (expireDate == null) return false;
    final daysUntilExpiry = expireDate!.difference(DateTime.now()).inDays;
    return daysUntilExpiry >= 0 && daysUntilExpiry <= 7;
  }

  double get expirationProgress {
    if (expireDate == null) return 0;
    if (produceDate == null) return 0;
    final total = expireDate!.difference(produceDate!).inDays;
    final elapsed = DateTime.now().difference(produceDate!).inDays;
    if (total <= 0) return 1;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  int get daysUntilExpiry {
    if (expireDate == null) return -1;
    return expireDate!.difference(DateTime.now()).inDays;
  }

  /// 是否为消耗品（有过期日期的物品归为消耗品，无过期日期归为耐用品）
  bool get isPerishable => expireDate != null;

  /// 持有天数
  int get daysOwned => DateTime.now().difference(createdAt).inDays;

  /// 日均持有成本 = price / 持有天数
  /// 返回 null 表示无法计算（无价格或持有 0 天）
  double? get dailyCost {
    if (price == null || price == 0) return null;
    final days = daysOwned;
    if (days <= 0) return null;
    return price! / days;
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'family_id': familyId,
      'name': name,
      'brand': brand,
      'category': category,
      'quantity': quantity,
      'max_quantity': maxQuantity,
      'unit': unit,
      'location': location,
      'produce_date': produceDate?.toIso8601String(),
      'expire_date': expireDate?.toIso8601String(),
      'low_stock_threshold': lowStockThreshold,
      'status': status,
      'added_by': addedBy,
      'owner_id': ownerId,
      'image_url': imageUrl,
      'notes': notes,
      'price': price,
      'barcode': barcode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      itemId: json['item_id'] as String,
      familyId: json['family_id'] as String,
      name: json['name'] as String,
      brand: json['brand'] ?? '',
      category: json['category'] as String,
      quantity: json['quantity'] as int,
      maxQuantity: json['max_quantity'] as int,
      unit: json['unit'] ?? '',
      location: json['location'] as String,
      produceDate: json['produce_date'] != null
          ? DateTime.parse(json['produce_date'] as String)
          : null,
      expireDate: json['expire_date'] != null
          ? DateTime.parse(json['expire_date'] as String)
          : null,
      lowStockThreshold: json['low_stock_threshold'] ?? 1,
      status: json['status'] ?? 'unopened',
      addedBy: json['added_by'] as String,
      ownerId: json['owner_id'] ?? 'family',
      imageUrl: json['image_url'] as String?,
      notes: json['notes'] as String?,
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      barcode: json['barcode'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}
