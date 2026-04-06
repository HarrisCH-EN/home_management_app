import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/widgets/item_card.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  String? _selectedCategory;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));
    final itemsAsync = ref.watch(itemsNotifierProvider);
    final categories = [s.inventoryAll];
    if (itemsAsync.hasValue) {
      final cats = itemsAsync.value!.map((e) => e.category).toSet().toList()
        ..sort();
      categories.addAll(cats);
    }

    final items = itemsAsync.when(
      data: (items) {
        var filtered = items;
        if (_selectedCategory != null && _selectedCategory != s.inventoryAll) {
          filtered = filtered
              .where((i) => i.category == _selectedCategory)
              .toList();
        }
        if (_searchQuery.isNotEmpty) {
          final q = _searchQuery.toLowerCase();
          filtered = filtered
              .where(
                (i) =>
                    i.name.toLowerCase().contains(q) ||
                    i.brand.toLowerCase().contains(q),
              )
              .toList();
        }
        return filtered;
      },
      loading: () => <Item>[],
      error: (_, __) => <Item>[],
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow.withValues(alpha: 0.04),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () =>
                                  Scaffold.of(context).openDrawer(),
                              icon: const Icon(
                                Icons.menu,
                                color: AppColors.primary,
                              ),
                              style: IconButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              s.inventoryTitle,
                              style: TextStyle(
                                fontFamily: AppTextStyles.headlineFont,
                                fontFamilyFallback:
                                    AppTextStyles.headlineFontFallback,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                fontStyle: FontStyle.italic,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.profile),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerHighest,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 20,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: s.inventorySearchHint,
                        hintStyle: TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
                          fontFamilyFallback:
                              AppTextStyles.headlineFontFallback,
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: Color(0x4D4A6741),
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.onSurfaceVariant,
                        ),
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          '${s.inventoryCategory}:',
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
                            fontFamilyFallback: AppTextStyles.bodyFontFallback,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: 36,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              itemBuilder: (context, index) {
                                final category = categories[index];
                                final isSelected =
                                    _selectedCategory == category ||
                                    (index == 0 && _selectedCategory == null);
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: FilterChip(
                                    label: Text(category),
                                    selected: isSelected,
                                    onSelected: (_) => setState(() {
                                      _selectedCategory = index == 0
                                          ? null
                                          : category;
                                    }),
                                    selectedColor: AppColors.secondaryFixed,
                                    labelStyle: TextStyle(
                                      color: isSelected
                                          ? AppColors.onSecondaryFixedVariant
                                          : AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            itemsAsync.when(
              data: (_) {
                if (items.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 64,
                            color: AppColors.onSurfaceVariant.withValues(
                              alpha: 0.3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            s.inventoryEmpty,
                            style: TextStyle(
                              fontFamily: AppTextStyles.headlineFont,
                              fontFamilyFallback:
                                  AppTextStyles.headlineFontFallback,
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                              color: AppColors.onSurfaceVariant.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Slidable(
                          key: ValueKey(item.itemId),
                          endActionPane: ActionPane(
                            motion: const ScrollMotion(),
                            children: [
                              SlidableAction(
                                onPressed: (_) =>
                                    _showEditDialog(context, item),
                                backgroundColor: AppColors.secondaryFixed,
                                foregroundColor:
                                    AppColors.onSecondaryFixedVariant,
                                icon: Icons.edit,
                                label: s.inventoryEdit,
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(16),
                                ),
                              ),
                              SlidableAction(
                                onPressed: (_) => _confirmDelete(context, item),
                                backgroundColor: AppColors.tertiary,
                                foregroundColor: AppColors.onTertiary,
                                icon: Icons.delete,
                                label: s.inventoryDelete,
                                borderRadius: const BorderRadius.horizontal(
                                  right: Radius.circular(16),
                                ),
                              ),
                            ],
                          ),
                          child: ItemCard(
                            item: item,
                            onTap: () => context.go(
                              AppRoutes.itemDetail.replaceAll(
                                ':itemId',
                                item.itemId,
                              ),
                            ),
                          ),
                        ),
                      );
                    }, childCount: items.length),
                  ),
                );
              },
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) =>
                  SliverFillRemaining(child: Center(child: Text('Error: $e'))),
            ),
          ],
        ),
      ),
      floatingActionButton: SizedBox(
        width: 64,
        height: 64,
        child: FloatingActionButton(
          onPressed: () => context.go(AppRoutes.barcodeScan),
          backgroundColor: AppColors.primary,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.qr_code_scanner,
                size: 24,
                color: AppColors.onPrimary,
              ),
              const SizedBox(height: 2),
              Text(
                s.homeScan,
                style: TextStyle(
                  fontFamily: AppTextStyles.bodyFont,
                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: AppColors.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Item item) {
    final s = S(ref.watch(l10nProvider));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(s.inventoryDeleteTitle),
        content: Text(s.inventoryDeleteConfirm(item.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.inventoryCancel),
          ),
          TextButton(
            onPressed: () {
              ref.read(itemsNotifierProvider.notifier).deleteItem(item.itemId);
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.tertiary),
            child: Text(s.inventoryDelete),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, Item item) {
    context.go(AppRoutes.editItem.replaceAll(':itemId', item.itemId));
  }
}
