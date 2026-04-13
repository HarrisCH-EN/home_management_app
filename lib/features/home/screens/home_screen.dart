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
import 'package:home_management_app/widgets/item_emoji_icon.dart';
import 'package:home_management_app/widgets/nav_drawer.dart';
import 'package:home_management_app/widgets/progress_bar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref.watch(l10nProvider));
    final allItems = ref.watch(allItemsProvider);
    final allItemList = allItems.value ?? <Item>[];

    final expiringItems = allItemList.where((i) => i.isExpiringSoon || i.isExpired).toList()
      ..sort((a, b) {
        if (a.expireDate == null) return 1;
        if (b.expireDate == null) return -1;
        return a.expireDate!.compareTo(b.expireDate!);
      });
    final lowStockItems = allItemList.where((i) => i.isLowStock).toList();
    final recentItems = (List<Item>.from(allItemList)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
        .take(6)
        .toList();
    final healthyCount = allItemList.where((i) => !i.isLowStock && !i.isExpired && !i.isExpiringSoon).length;
    final healthyRate = allItemList.isEmpty ? 0 : ((healthyCount / allItemList.length) * 100).round();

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
                            fontFamilyFallback: AppTextStyles.headlineFontFallback,
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            fontStyle: FontStyle.italic,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _CircleActionButton(
                          icon: Icons.search,
                          onTap: () => context.push(AppRoutes.search),
                        ),
                        const SizedBox(width: 10),
                        _CircleActionButton(
                          icon: Icons.person,
                          onTap: () => context.go(AppRoutes.profile),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: _OverviewCard(
                  s: s,
                  totalItems: allItemList.length,
                  expiringCount: expiringItems.length,
                  lowStockCount: lowStockItems.length,
                  healthyRate: healthyRate,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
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
                        expiringItems.isEmpty ? s.dashPlaceholder : '${expiringItems.length} ${s.homeSoonExpire}',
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
            if (expiringItems.isEmpty)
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
                    final item = expiringItems[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _AlertItemRow(item: item, s: s),
                    );
                  }, childCount: expiringItems.length.clamp(0, 4)),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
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
                      lowStockItems.isEmpty ? s.dashPlaceholder : '${lowStockItems.length} ${s.homeLowStock}',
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
            if (lowStockItems.isEmpty)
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
                    final item = lowStockItems[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _AlertItemRow(item: item, s: s),
                    );
                  }, childCount: lowStockItems.length.clamp(0, 4)),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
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
                  itemCount: recentItems.length,
                  itemBuilder: (context, index) {
                    final item = recentItems[index];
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

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
        child: Icon(
          icon,
          size: 20,
          color: AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final S s;
  final int totalItems;
  final int expiringCount;
  final int lowStockCount;
  final int healthyRate;

  const _OverviewCard({
    required this.s,
    required this.totalItems,
    required this.expiringCount,
    required this.lowStockCount,
    required this.healthyRate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _OverviewMetricTile(
              label: s.statsTotalItems,
              value: '$totalItems',
              accentColor: AppColors.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _OverviewMetricTile(
              label: s.homeSoonExpire,
              value: '$expiringCount',
              accentColor: AppColors.tertiary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _OverviewMetricTile(
              label: s.homeLowStock,
              value: '$lowStockCount',
              accentColor: AppColors.secondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _OverviewMetricTile(
              label: s.homeHealthyRate,
              value: '$healthyRate%',
              accentColor: AppColors.primaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;

  const _OverviewMetricTile({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: accentColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: AppTextStyles.headlineFontFallback,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppColors.onSurfaceVariant,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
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
    final isExpiryAlert = item.isExpired || item.isExpiringSoon;
    final statusLabel = item.isExpired
        ? s.cardExpired
        : item.isExpiringSoon
            ? '${item.daysUntilExpiry}${s.homeDaysLeft}'
            : s.cardLowStock;
    final statusColor = item.isExpired
        ? AppColors.error
        : item.isExpiringSoon
            ? AppColors.tertiary
            : AppColors.tertiary;

    return GestureDetector(
      onTap: () => context.go(AppRoutes.itemDetail.replaceAll(':itemId', item.itemId)),
      child: Container(
        padding: const EdgeInsets.all(10),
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
                            errorBuilder: (context, error, stackTrace) =>
                                ItemEmojiIcon(name: item.name, category: item.category, size: 40),
                          )
                        : Image.file(
                            File(item.imageUrl!),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                ItemEmojiIcon(name: item.name, category: item.category, size: 40),
                          ))
                  : ItemEmojiIcon(name: item.name, category: item.category, size: 40),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: TextStyle(
                            fontFamily: AppTextStyles.headlineFont,
                            fontFamilyFallback: AppTextStyles.headlineFontFallback,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
                            fontFamilyFallback: AppTextStyles.bodyFontFallback,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 11,
                        color: AppColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          s.location(item.location),
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
                            fontFamilyFallback: AppTextStyles.bodyFontFallback,
                            fontSize: 10,
                            color: AppColors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '·',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${item.quantity}/${item.maxQuantity} ${s.unit(item.unit)}',
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  AppProgressBar(
                    value: isExpiryAlert ? item.expirationProgress : item.stockPercentage,
                    height: 4,
                  ),
                ],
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
      onTap: () => context.go(AppRoutes.itemDetail.replaceAll(':itemId', item.itemId)),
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
                                errorBuilder: (context, error, stackTrace) =>
                                    ItemEmojiIcon(name: item.name, category: item.category, size: 48),
                              )
                            : Image.file(
                                File(item.imageUrl!),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    ItemEmojiIcon(name: item.name, category: item.category, size: 48),
                              ))
                      else
                        ItemEmojiIcon(name: item.name, category: item.category, size: 48),
                      if (item.isLowStock)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.tertiaryFixed,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              s.cardLowStock,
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
              const SizedBox(height: 2),
              Text(
                s.category(item.category),
                style: TextStyle(
                  fontFamily: AppTextStyles.bodyFont,
                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                  fontSize: 11,
                  color: AppColors.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
