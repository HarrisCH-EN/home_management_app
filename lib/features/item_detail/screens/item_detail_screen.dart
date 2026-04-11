import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/shopping_list_item.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/widgets/progress_bar.dart';
import 'package:uuid/uuid.dart';

class ItemDetailScreen extends ConsumerWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref.watch(l10nProvider));
    final itemAsync = ref.watch(itemByIdProvider(itemId));
    final currentUserId = ref.watch(currentUserIdProvider);
    final memberNames = ref.watch(memberNameByIdProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: itemAsync.when(
          data: (item) {
            if (item == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.inventory_2,
                      size: 64,
                      color: AppColors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.detailNotFound,
                      style: TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: AppTextStyles.bodyFontFallback,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go(AppRoutes.inventory),
                      child: Text(s.detailBackToInventory),
                    ),
                  ],
                ),
              );
            }
            final curatorName = memberNames[item.addedBy] ?? item.addedBy;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.inventory);
                            }
                          },
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          s.detailArchiveTitle,
                          style: TextStyle(
                            fontFamily: AppTextStyles.headlineFont,
                            fontFamilyFallback:
                                AppTextStyles.headlineFontFallback,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                            color: AppColors.primary,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => context.go(AppRoutes.inventory),
                              icon: const Icon(
                                Icons.search,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context.go(AppRoutes.profile),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerHighest,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person,
                                  size: 18,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Stack(
                            children: [
                              Transform.rotate(
                                angle: -0.03,
                                child: AspectRatio(
                                  aspectRatio: 0.8,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child:
                                        item.imageUrl != null &&
                                            item.imageUrl!.isNotEmpty
                                        ? (item.imageUrl!.startsWith('http')
                                              ? Image.network(
                                                  item.imageUrl!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) =>
                                                      const Center(
                                                        child: Icon(
                                                          Icons.inventory_2,
                                                          size: 64,
                                                          color: AppColors
                                                              .onSurfaceVariant,
                                                        ),
                                                      ),
                                                )
                                              : Image.file(
                                                  File(item.imageUrl!),
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) =>
                                                      const Center(
                                                        child: Icon(
                                                          Icons.inventory_2,
                                                          size: 64,
                                                          color: AppColors
                                                              .onSurfaceVariant,
                                                        ),
                                                      ),
                                                ))
                                        : const Center(
                                            child: Icon(
                                              Icons.inventory_2,
                                              size: 64,
                                              color: AppColors.onSurfaceVariant,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    s.detailStockedPct(
                                      (item.stockPercentage * 100).toInt(),
                                    ),
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.bodyFont,
                                      fontFamilyFallback:
                                          AppTextStyles.bodyFontFallback,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                      color: AppColors.onPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondaryFixed,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      s.category(item.category),
                                      style: TextStyle(
                                        fontFamily: AppTextStyles.bodyFont,
                                        fontFamilyFallback:
                                            AppTextStyles.bodyFontFallback,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            AppColors.onSecondaryFixedVariant,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'ID: ${item.itemId.substring(0, 6)}',
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.bodyFont,
                                      fontFamilyFallback:
                                          AppTextStyles.bodyFontFallback,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                item.name,
                                style: TextStyle(
                                  fontFamily: AppTextStyles.headlineFont,
                                  fontFamilyFallback:
                                      AppTextStyles.headlineFontFallback,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.brand.isNotEmpty
                                    ? item.brand
                                    : s.detailUnknownBrand,
                                style: TextStyle(
                                  fontFamily: AppTextStyles.headlineFont,
                                  fontFamilyFallback:
                                      AppTextStyles.headlineFontFallback,
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.primaryContainer,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _StatGrid(item: item, s: s),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ActionButton(
                            label: s.detailUseOne,
                            backgroundColor: AppColors.primary,
                            textColor: AppColors.onPrimary,
                            onTap: () {
                              ref
                                  .read(itemsNotifierProvider.notifier)
                                  .useOneItem(item.itemId);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${s.detailUseOne} - ${item.name}',
                                  ),
                                  backgroundColor: AppColors.secondary,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ActionButton(
                            label: s.detailAddToList,
                            backgroundColor: AppColors.secondary,
                            textColor: AppColors.onSecondary,
                            onTap: () async {
                              await ref
                                  .read(shoppingListProvider.notifier)
                                  .addItem(
                                    ShoppingListItem(
                                      listId: const Uuid().v4(),
                                      familyId: item.familyId,
                                      itemName: item.name,
                                      quantity:
                                          item.maxQuantity - item.quantity > 0
                                          ? item.maxQuantity - item.quantity
                                          : 1,
                                      addedBy: currentUserId,
                                      createdAt: DateTime.now(),
                                    ),
                                  );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${item.name} ${s.detailAddToList}',
                                  ),
                                  backgroundColor: AppColors.secondary,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ActionButton(
                            label: s.detailEdit,
                            backgroundColor: Colors.transparent,
                            textColor: AppColors.primary,
                            borderColor: AppColors.outlineVariant,
                            onTap: () => context.go(
                              AppRoutes.editItem.replaceAll(
                                ':itemId',
                                item.itemId,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ActionButton(
                            label: s.inventoryDelete,
                            backgroundColor: AppColors.error,
                            textColor: AppColors.onError,
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  title: Text(s.inventoryDeleteTitle),
                                  content: Text(
                                    s.inventoryDeleteConfirm(item.name),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: Text(s.inventoryCancel),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        ref
                                            .read(
                                              itemsNotifierProvider.notifier,
                                            )
                                            .deleteItem(item.itemId);
                                        context.go(AppRoutes.inventory);
                                      },
                                      child: Text(s.inventoryDelete),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                    child: Text(
                      s.detailVitalStats,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                title: s.detailStockLevel,
                                value:
                                    '${item.quantity}/${item.maxQuantity} ${item.unit}',
                                progress: item.stockPercentage,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                title: s.detailFreshnessLock,
                                value: item.expireDate != null
                                    ? '${item.daysUntilExpiry > 0 ? item.daysUntilExpiry : 0} ${s.detailDaysLeft}'
                                    : s.detailNoExpiry,
                                progress: item.expirationProgress,
                              ),
                            ),
                          ],
                        ),
                        if (item.price != null) ...[
                          const SizedBox(height: 12),
                          _StatCardNoProgress(
                            title: 'Price',
                            value: '¥${item.price!.toStringAsFixed(2)}',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                    child: Text(
                      s.detailCuratorInfo,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                curatorName.substring(0, 1).toUpperCase(),
                                style: TextStyle(
                                  fontFamily: AppTextStyles.headlineFont,
                                  fontFamilyFallback:
                                      AppTextStyles.headlineFontFallback,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  curatorName,
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.headlineFont,
                                    fontFamilyFallback:
                                        AppTextStyles.headlineFontFallback,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  '${s.detailAdded} ${_formatDate(item.createdAt)}',
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.bodyFont,
                                    fontFamilyFallback:
                                        AppTextStyles.bodyFontFallback,
                                    fontSize: 11,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                    child: Text(
                      s.detailUsageHistory,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _HistoryEntry(
                        icon: Icons.add_circle,
                        iconColor: AppColors.secondary,
                        action: s.detailViewItemRegistered,
                        date: _formatDate(item.createdAt),
                        location: s.location(item.location),
                      ),
                      _HistoryEntry(
                        icon: Icons.visibility,
                        iconColor: AppColors.primary,
                        action: s.detailStockChecked,
                        date: _formatDate(item.updatedAt),
                        location: s.location(item.location),
                      ),
                      _HistoryEntry(
                        icon: Icons.edit,
                        iconColor: AppColors.tertiary,
                        action: s.detailDetailsUpdated,
                        date: _formatDate(item.updatedAt),
                        location: s.location(item.location),
                      ),
                      TextButton(
                        onPressed: () => _showComingSoon(context, s),
                        child: Text(s.detailViewFullLedger),
                      ),
                    ]),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _showComingSoon(BuildContext context, S s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(s.detailComingSoon),
        content: Text(s.detailComingSoonMsg),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  final dynamic item;
  final S s;
  const _StatGrid({this.item, required this.s});

  @override
  Widget build(BuildContext context) {
    if (item == null) return const SizedBox.shrink();
    return Column(
      children: [
        Row(
          children: [
            _StatItem(
              label: s.addItemQuantity,
              value: '${item.quantity} ${item.unit}',
            ),
            const SizedBox(width: 8),
            _StatItem(
              label: s.addItemLocation,
              value: s.location(item.location),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _StatItem(
              label: s.status(item.status),
              value: s.status(item.status),
            ),
            const SizedBox(width: 8),
            _StatItem(
              label: s.homeExpires,
              value: item.expireDate != null
                  ? _formatDate(item.expireDate)
                  : s.detailNoExpiry,
            ),
          ],
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;
  final VoidCallback onTap;
  const _ActionButton({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: borderColor != null ? Border.all(color: borderColor!) : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCardNoProgress extends StatelessWidget {
  final String title;
  final String value;
  const _StatCardNoProgress({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: AppTextStyles.headlineFontFallback,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final double progress;
  const _StatCard({
    required this.title,
    required this.value,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: AppTextStyles.headlineFontFallback,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          AppProgressBar(value: progress),
        ],
      ),
    );
  }
}

class _HistoryEntry extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String action;
  final String date;
  final String location;
  const _HistoryEntry({
    required this.icon,
    required this.iconColor,
    required this.action,
    required this.date,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  action,
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  '$date · $location',
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    fontSize: 11,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
