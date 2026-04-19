import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/items_provider.dart';

class MonthlySpendPoint {
  final int year;
  final int month;
  final double amount;

  const MonthlySpendPoint({
    required this.year,
    required this.month,
    required this.amount,
  });
}

class CategoryShare {
  final String key;
  final double value;

  const CategoryShare({required this.key, required this.value});
}

class InventoryStatistics {
  final int totalItems;
  final int expiredItems;
  final int lowStockItems;
  final int expiringSoonItems;
  final double monthlySpend;
  final double moneyLost;
  final double wasteReductionRate;
  final List<MonthlySpendPoint> monthlyTrend;
  final List<CategoryShare> categoryShares;
  final String recommendationCategoryKey;
  final int protectedItemsThisMonth;

  const InventoryStatistics({
    required this.totalItems,
    required this.expiredItems,
    required this.lowStockItems,
    required this.expiringSoonItems,
    required this.monthlySpend,
    required this.moneyLost,
    required this.wasteReductionRate,
    required this.monthlyTrend,
    required this.categoryShares,
    required this.recommendationCategoryKey,
    required this.protectedItemsThisMonth,
  });

  factory InventoryStatistics.fromItems(List<Item> items) {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    final monthlyItems = items.where(
      (item) =>
          item.createdAt.year == now.year && item.createdAt.month == now.month,
    );

    final monthlySpend = monthlyItems.fold<double>(
      0,
      (sum, item) => sum + _effectiveItemValue(item),
    );

    final expiredItems = items.where((item) => item.isExpired).toList();
    final expiringSoonItems = items.where((item) => item.isExpiringSoon).length;
    final lowStockItems = items.where((item) => item.isLowStock).length;
    final moneyLost = expiredItems.fold<double>(
      0,
      (sum, item) => sum + _effectiveItemValue(item),
    );

    final perishableItems = items.where((item) => item.isPerishable).toList();
    final healthyPerishableCount = perishableItems.where(
      (item) => !item.isExpired,
    ).length;
    final wasteReductionRate = perishableItems.isEmpty
        ? 1
        : healthyPerishableCount / perishableItems.length;

    final protectedItemsThisMonth = items.where((item) {
      if (!item.isPerishable || item.isExpired) return false;
      return item.updatedAt.isAfter(monthStart);
    }).length;

    final categoryBuckets = <String, int>{};
    for (final item in items) {
      final key = _normalizeCategory(item.category);
      categoryBuckets[key] = (categoryBuckets[key] ?? 0) + item.quantity;
    }

    final totalCategoryCount = categoryBuckets.values.fold<int>(
      0,
      (sum, value) => sum + value,
    );
    final categoryShares = categoryBuckets.entries
        .map(
          (entry) => CategoryShare(
            key: entry.key,
            value: totalCategoryCount == 0
                ? 0
                : entry.value / totalCategoryCount,
          ),
        )
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final recommendationCategoryKey = _pickRecommendationCategory(
      items,
      categoryBuckets,
    );

    return InventoryStatistics(
      totalItems: items.length,
      expiredItems: expiredItems.length,
      lowStockItems: lowStockItems,
      expiringSoonItems: expiringSoonItems,
      monthlySpend: monthlySpend,
      moneyLost: moneyLost,
      wasteReductionRate: wasteReductionRate.clamp(0.0, 1.0).toDouble(),
      monthlyTrend: _buildMonthlyTrend(items, now),
      categoryShares: categoryShares.take(3).toList(),
      recommendationCategoryKey: recommendationCategoryKey,
      protectedItemsThisMonth: protectedItemsThisMonth,
    );
  }
}

final inventoryStatisticsProvider = FutureProvider<InventoryStatistics>((ref) async {
  final items = await ref.watch(allItemsProvider.future);
  return InventoryStatistics.fromItems(items);
});

List<MonthlySpendPoint> _buildMonthlyTrend(List<Item> items, DateTime now) {
  return List.generate(7, (index) {
    final target = DateTime(now.year, now.month - (6 - index));
    final amount = items
        .where(
          (item) =>
              item.createdAt.year == target.year &&
              item.createdAt.month == target.month,
        )
        .fold<double>(0, (sum, item) => sum + _effectiveItemValue(item));

    return MonthlySpendPoint(
      year: target.year,
      month: target.month,
      amount: amount,
    );
  });
}

double _effectiveItemValue(Item item) {
  final price = item.price;
  if (price == null || price <= 0) return 0;
  final quantity = item.quantity <= 0 ? 1 : item.quantity;
  return price * quantity;
}

String _normalizeCategory(String category) {
  if (category.startsWith('Medicine') || category == 'Medicine') {
    return 'medicine';
  }
  if (category.startsWith('Home') || category == 'Home' || category.startsWith('Care')) {
    return 'household';
  }
  if (category.startsWith('Food') ||
      category == 'Food' ||
      category.startsWith('Drink') ||
      category == 'Drinks') {
    return 'food';
  }
  return 'household';
}

String _pickRecommendationCategory(
  List<Item> items,
  Map<String, int> categoryBuckets,
) {
  final expiredByCategory = <String, int>{};
  for (final item in items.where((item) => item.isExpired)) {
    final key = _normalizeCategory(item.category);
    expiredByCategory[key] = (expiredByCategory[key] ?? 0) + item.quantity;
  }

  if (expiredByCategory.isNotEmpty) {
    final sortedExpired = expiredByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedExpired.first.key;
  }

  if (categoryBuckets.isNotEmpty) {
    final sortedCategories = categoryBuckets.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedCategories.first.key;
  }

  return 'food';
}
