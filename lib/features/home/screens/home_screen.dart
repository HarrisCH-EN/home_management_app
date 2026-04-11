import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/widgets/nav_drawer.dart';
import 'package:home_management_app/widgets/progress_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _selectedCategory;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));
    final allItems = ref.watch(allItemsProvider);

    final categories = [s.inventoryAll];
    List<Item> allItemList = [];
    if (allItems.hasValue) {
      allItemList = allItems.value!;
      final cats = allItemList.map((e) => e.category).toSet().toList()..sort();
      categories.addAll(cats);
    }

    final searchQuery = _searchQuery.trim().toLowerCase();
    final categoryFiltered = _selectedCategory == null
        ? allItemList
        : allItemList.where((i) => i.category == _selectedCategory).toList();
    final filtered = searchQuery.isEmpty
        ? categoryFiltered
        : categoryFiltered.where((i) {
            final name = i.name.toLowerCase();
            final brand = i.brand.toLowerCase();
            return name.contains(searchQuery) || brand.contains(searchQuery);
          }).toList();

    // Derive sections from filtered list
    final filteredExpiring =
        filtered.where((i) => i.isExpiringSoon || i.isExpired).toList()
          ..sort((a, b) {
            if (a.expireDate == null) return 1;
            if (b.expireDate == null) return -1;
            return a.expireDate!.compareTo(b.expireDate!);
          });
    final filteredLowStock = filtered.where((i) => i.isLowStock).toList();
    final filteredRecent = (List<Item>.from(
      filtered,
    )..sort((a, b) => b.createdAt.compareTo(a.createdAt))).take(6).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const DrawerMenuButton(),
                        const SizedBox(width: 8),
                        Text(
                          s.appTitle,
                          style: TextStyle(
                            fontFamily: AppTextStyles.headlineFont,
                            fontFamilyFallback:
                                AppTextStyles.headlineFontFallback,
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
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
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: s.homeSearchHint,
                    hintStyle: TextStyle(
                      fontFamily: AppTextStyles.headlineFont,
                      fontFamilyFallback: AppTextStyles.headlineFontFallback,
                      fontSize: 18,
                      fontStyle: FontStyle.italic,
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.onSurfaceVariant,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _QuickActionCard(
                        icon: Icons.camera_alt,
                        label: s.homeAiImport,
                        backgroundColor: AppColors.primary,
                        iconColor: AppColors.onPrimary,
                        textColor: AppColors.onPrimary,
                        onTap: () => context.go('${AppRoutes.addItem}?import=1'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.edit_note,
                        label: s.homeAddItem,
                        backgroundColor: AppColors.surfaceContainerHigh,
                        iconColor: AppColors.primary,
                        onTap: () => context.go(AppRoutes.addItem),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected =
                        _selectedCategory == category ||
                        (index == 0 && _selectedCategory == null);
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text(index == 0 ? category : s.category(category)),
                        selected: isSelected,
                        onSelected: (_) => setState(() {
                          _selectedCategory = index == 0 ? null : category;
                        }),
                        selectedColor: AppColors.secondaryFixed,
                        labelStyle: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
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
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.homeSoonExpire,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    if (allItemList.isNotEmpty)
                      Text(
                        filteredExpiring.isEmpty
                            ? s.dashPlaceholder
                            : '${filteredExpiring.length} ${s.homeSoonExpire}',
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: AppColors.tertiary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (filteredExpiring.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: _EmptyStateCard(s: s),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = filteredExpiring[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _AlertItemRow(item: item, s: s),
                    );
                  }, childCount: filteredExpiring.length.clamp(0, 4)),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.homeLowStock,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      filteredLowStock.isEmpty
                          ? s.dashPlaceholder
                          : '${filteredLowStock.length} ${s.homeLowStock}',
                      style: TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: AppTextStyles.bodyFontFallback,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: AppColors.tertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (filteredLowStock.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: _EmptyStateCard(s: s),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = filteredLowStock[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _AlertItemRow(item: item, s: s),
                    );
                  }, childCount: filteredLowStock.length.clamp(0, 4)),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.homeRecentlyAdded,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.inventory),
                      child: Text(
                        s.homeViewAll.toUpperCase(),
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: filteredRecent.length,
                  itemBuilder: (context, index) {
                    final item = filteredRecent[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: _RecentItemCard(item: item, s: s),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color iconColor;
  final Color? textColor;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.iconColor,
    this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: backgroundColor == AppColors.primary
              ? [
                  BoxShadow(
                    color: AppColors.shadow.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: iconColor),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertItemRow extends StatelessWidget {
  final Item item;
  final S s;

  const _AlertItemRow({required this.item, required this.s});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          context.go(AppRoutes.itemDetail.replaceAll(':itemId', item.itemId)),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.antiAlias,
              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                  ? (item.imageUrl!.startsWith('http')
                        ? Image.network(
                            item.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.inventory_2,
                              size: 16,
                              color: AppColors.onSurfaceVariant,
                            ),
                          )
                        : Image.file(
                            File(item.imageUrl!),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.inventory_2,
                              size: 16,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ))
                  : const Icon(
                      Icons.inventory_2,
                      size: 16,
                      color: AppColors.onSurfaceVariant,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontFamily: AppTextStyles.headlineFont,
                      fontFamilyFallback: AppTextStyles.headlineFontFallback,
                      fontSize: 14,
                      color: AppColors.primary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    item.isExpired
                        ? s.cardExpired
                        : item.isExpiringSoon
                        ? '${item.daysUntilExpiry} ${s.detailDaysLeft}'
                        : '${item.stockPercentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontFamilyFallback: AppTextStyles.bodyFontFallback,
                      fontSize: 10,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 48,
              child: AppProgressBar(
                value: item.isExpired || item.isExpiringSoon
                    ? item.expirationProgress
                    : item.stockPercentage,
                height: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentItemCard extends StatelessWidget {
  final Item item;
  final S s;

  const _RecentItemCard({required this.item, required this.s});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          context.go(AppRoutes.itemDetail.replaceAll(':itemId', item.itemId)),
      child: SizedBox(
        width: 144,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                        (item.imageUrl!.startsWith('http')
                            ? Image.network(
                                item.imageUrl!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (
                                  context,
                                  error,
                                  stackTrace,
                                ) => const Center(
                                  child: Icon(
                                    Icons.inventory_2,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              )
                            : Image.file(
                                File(item.imageUrl!),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (
                                  context,
                                  error,
                                  stackTrace,
                                ) => const Center(
                                  child: Icon(
                                    Icons.inventory_2,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ))
                      else
                        const Center(
                          child: Icon(
                            Icons.inventory_2,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: item.isLowStock
                                ? AppColors.tertiaryFixed
                                : AppColors.secondaryFixed,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.isLowStock ? s.cardLowStock : s.cardHealthy,
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.name,
                style: TextStyle(
                  fontFamily: AppTextStyles.headlineFont,
                  fontFamilyFallback: AppTextStyles.headlineFontFallback,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                item.addedBy,
                style: TextStyle(
                  fontFamily: AppTextStyles.bodyFont,
                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final S s;
  const _EmptyStateCard({required this.s});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 36,
            color: AppColors.secondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            s.inventoryEmpty,
            style: TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: AppTextStyles.headlineFontFallback,
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
