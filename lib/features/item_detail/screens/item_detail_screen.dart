import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/models/item_transaction.dart';
import 'package:home_management_app/data/models/shopping_list_item.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/widgets/item_emoji_icon.dart';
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
                    const Icon(Icons.inventory_2, size: 64, color: AppColors.onSurfaceVariant),
                    const SizedBox(height: 16),
                    Text(s.detailNotFound, style: TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    )),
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
            final parentKey = CategoryGroup.parentKeyOf(item.category);
            final parentLabel = parentKey != null ? s.category(parentKey) : '';
            final subLabel = s.category(item.category);
            final categoryLabel = parentLabel.isNotEmpty && parentLabel != subLabel
                ? '$parentLabel · $subLabel'
                : subLabel;

            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                // ── Top bar ──
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.inventory);
                          }
                        },
                        icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                      ),
                      Expanded(
                        child: Text(
                          s.detailTitle,
                          style: TextStyle(
                            fontFamily: AppTextStyles.headlineFont,
                            fontFamilyFallback: AppTextStyles.headlineFontFallback,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => context.push(
                          AppRoutes.editItem.replaceAll(':itemId', item.itemId),
                        ),
                        icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),

                // ── Header: image + name + brand + tags ──
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                    GestureDetector(
                      onTap: item.imageUrl != null && item.imageUrl!.isNotEmpty
                          ? () => showDialog<void>(
                                context: context,
                                builder: (_) => _ItemImagePreviewDialog(item: item, s: s),
                              )
                          : null,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                              (item.imageUrl!.startsWith('http')
                                  ? Image.network(
                                      item.imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          ItemEmojiIcon(name: item.name, category: item.category, size: 72),
                                    )
                                  : Image.file(
                                      File(item.imageUrl!),
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          ItemEmojiIcon(name: item.name, category: item.category, size: 72),
                                    ))
                            else
                              ItemEmojiIcon(name: item.name, category: item.category, size: 72),
                            if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                              Positioned(
                                left: 6,
                                right: 6,
                                bottom: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black45,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    s.detailImagePreviewHint,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.bodyFont,
                                      fontFamilyFallback: AppTextStyles.bodyFontFallback,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: TextStyle(
                                fontFamily: AppTextStyles.headlineFont,
                                fontFamilyFallback: AppTextStyles.headlineFontFallback,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                                height: 1.2,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (item.brand.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                item.brand,
                                style: TextStyle(
                                  fontFamily: AppTextStyles.bodyFont,
                                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                                  fontSize: 14,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(height: 6),
                            Text(
                              categoryLabel,
                              style: TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
                                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                                fontSize: 12,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Progress bars ──
                _ProgressRow(
                  label: s.detailStockLevel,
                  value: item.stockPercentage,
                  percent: (item.stockPercentage * 100).toInt(),
                  trailing: '${item.quantity}/${item.maxQuantity} ${s.unit(item.unit)}',
                ),
                if (item.expireDate != null) ...[
                  const SizedBox(height: 10),
                  _ProgressRow(
                    label: s.detailFreshnessLock,
                    value: 1.0 - item.expirationProgress,
                    percent: ((1.0 - item.expirationProgress) * 100).toInt(),
                    trailing: item.daysUntilExpiry >= 0
                        ? '${item.daysUntilExpiry} ${s.detailDaysLeft}'
                        : s.detailNoExpiry,
                    isWarning: item.isExpired || item.isExpiringSoon,
                  ),
                ],

                // ── Action buttons ──
                Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          label: s.detailUseOne,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          textColor: AppColors.primary,
                          onTap: () async {
                            final result = await ref.read(itemsNotifierProvider.notifier)
                                .consumeItem(item.itemId);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${item.name} -1'),
                                backgroundColor: AppColors.secondary,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                action: result != null ? SnackBarAction(
                                  label: s.commonUndo,
                                  textColor: Colors.white,
                                  onPressed: () {
                                    ref.read(itemsNotifierProvider.notifier)
                                        .undoConsume(item.itemId, 1);
                                  },
                                ) : null,
                              ),
                            );
                          },
                          onLongPress: item.quantity > 1 ? () {
                            _showConsumeAmountDialog(context, ref, item, s);
                          } : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionButton(
                          label: s.detailAddToList,
                          backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
                          textColor: AppColors.secondary,
                          onTap: () async {
                            await ref.read(shoppingListProvider.notifier).addItem(
                              ShoppingListItem(
                                listId: const Uuid().v4(),
                                familyId: item.familyId,
                                itemName: item.name,
                                quantity: item.maxQuantity - item.quantity > 0
                                    ? item.maxQuantity - item.quantity
                                    : 1,
                                addedBy: currentUserId,
                                createdAt: DateTime.now(),
                              ),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${item.name} ${s.detailAddToList}'),
                                backgroundColor: AppColors.secondary,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Basic info section ──
                _SectionHeader(title: s.detailBasicInfo),
                _InfoRow(label: s.addItemLocation, value: s.location(item.location)),
                if (item.price != null)
                  _InfoRow(label: s.commonPrice, value: '¥${item.price!.toStringAsFixed(2)}'),
                if (item.produceDate != null)
                  _InfoRow(label: s.addItemProducedOn, value: s.formatDate(item.produceDate!)),
                if (item.expireDate != null)
                  _InfoRow(
                    label: s.addItemExpiresBy,
                    value: s.formatDate(item.expireDate!),
                    valueColor: item.isExpired
                        ? AppColors.error
                        : item.isExpiringSoon
                            ? AppColors.tertiary
                            : null,
                    valueBold: item.isExpired || item.isExpiringSoon,
                  ),
                if (item.notes != null && item.notes!.isNotEmpty)
                  _InfoRow(label: s.addItemNotes, value: item.notes!),

                // ── Record info section ──
                _SectionHeader(title: s.detailRecordInfo),
                _InfoRow(label: s.detailAddedBy, value: curatorName),
                _InfoRow(label: s.detailCreatedAt, value: s.formatDate(item.createdAt)),
                _InfoRow(label: s.detailUpdatedAt, value: s.formatDate(item.updatedAt)),

                // ── Recent activity (transaction log) ──
                _SectionHeader(title: s.detailRecentActivity),
                Consumer(builder: (context, ref, _) {
                  final txAsync = ref.watch(itemTransactionsProvider(item.itemId));
                  return txAsync.when(
                    data: (txList) {
                      if (txList.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            '--',
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback: AppTextStyles.bodyFontFallback,
                              fontSize: 13,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: txList.map((tx) => _TransactionRow(tx: tx, s: s)).toList(),
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                    error: (error, stackTrace) => const SizedBox.shrink(),
                  );
                }),

                // ── Delete button ──
                Padding(
                  padding: const EdgeInsets.only(top: 32, bottom: 48),
                  child: GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          title: Text(s.inventoryDeleteTitle),
                          content: Text(s.inventoryDeleteConfirm(item.name)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: Text(s.inventoryCancel),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                ref.read(itemsNotifierProvider.notifier).deleteItem(item.itemId);
                                context.go(AppRoutes.inventory);
                              },
                              child: Text(s.inventoryDelete),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          s.detailDeleteItem,
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
                            fontFamilyFallback: AppTextStyles.bodyFontFallback,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(s.commonErrorWithDetails(e))),
        ),
      ),
    );
  }
}

// ── Reusable widgets ──

void _showConsumeAmountDialog(BuildContext context, WidgetRef ref, dynamic item, S s) {
  int amount = 1;
  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(s.detailConsumeTitle, style: TextStyle(
          fontFamily: AppTextStyles.headlineFont,
          fontFamilyFallback: AppTextStyles.headlineFontFallback,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        )),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: amount > 1 ? () => setState(() => amount--) : null,
              icon: const Icon(Icons.remove_circle_outline),
              color: AppColors.primary,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '$amount',
                style: TextStyle(
                  fontFamily: AppTextStyles.headlineFont,
                  fontFamilyFallback: AppTextStyles.headlineFontFallback,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            IconButton(
              onPressed: amount < item.quantity ? () => setState(() => amount++) : null,
              icon: const Icon(Icons.add_circle_outline),
              color: AppColors.primary,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.inventoryCancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final result = await ref.read(itemsNotifierProvider.notifier)
                  .consumeItem(item.itemId, amount: amount);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(s.detailConsumeAmount(item.name, amount)),
                  backgroundColor: AppColors.secondary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  action: result != null ? SnackBarAction(
                    label: s.commonUndo,
                    textColor: Colors.white,
                    onPressed: () {
                      ref.read(itemsNotifierProvider.notifier)
                          .undoConsume(item.itemId, amount);
                    },
                  ) : null,
                ),
              );
            },
            child: Text(s.commonConfirm),
          ),
        ],
      ),
    ),
  );
}

class _ItemImagePreviewDialog extends StatelessWidget {
  final Item item;
  final S s;

  const _ItemImagePreviewDialog({required this.item, required this.s});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: Colors.black87,
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4,
              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                  ? (item.imageUrl!.startsWith('http')
                      ? Image.network(
                          item.imageUrl!,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Center(
                            child: ItemEmojiIcon(name: item.name, category: item.category, size: 120),
                          ),
                        )
                      : Image.file(
                          File(item.imageUrl!),
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Center(
                            child: ItemEmojiIcon(name: item.name, category: item.category, size: 120),
                          ),
                        ))
                  : Center(
                      child: ItemEmojiIcon(name: item.name, category: item.category, size: 120),
                    ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: Colors.white),
              tooltip: s.detailImagePreviewClose,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final String label;
  final double value;
  final int percent;
  final String trailing;
  final bool isWarning;

  const _ProgressRow({
    required this.label,
    required this.value,
    required this.percent,
    required this.trailing,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTextStyles.bodyFont,
                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Text(
                trailing,
                style: TextStyle(
                  fontFamily: AppTextStyles.bodyFont,
                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isWarning ? AppColors.error : AppColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: AppProgressBar(value: value)),
              const SizedBox(width: 10),
              SizedBox(
                width: 38,
                child: Text(
                  '$percent%',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppProgressBar.getColorForValue(value),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: AppTextStyles.headlineFontFallback,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          const Divider(height: 1, color: AppColors.outlineVariant),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool valueBold;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                fontSize: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                fontSize: 14,
                fontWeight: valueBold ? FontWeight.w700 : FontWeight.w500,
                color: valueColor ?? AppColors.onSurface,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _ActionButton({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  final ItemTransaction tx;
  final S s;

  const _TransactionRow({required this.tx, required this.s});

  String _sourceLabel() {
    switch (tx.source) {
      case TransactionSource.manual:
        return s.txSourceManual;
      case TransactionSource.batchImport:
        return s.txSourceBatchImport;
      case TransactionSource.shoppingReceived:
        return s.txSourceShoppingReceived;
      case TransactionSource.quickConsume:
        return s.txSourceQuickConsume;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIn = tx.type == TransactionType.stockIn;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isIn
                  ? AppColors.secondary.withValues(alpha: 0.15)
                  : AppColors.tertiary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isIn ? Icons.add : Icons.remove,
              size: 16,
              color: isIn ? AppColors.secondary : AppColors.tertiary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${isIn ? "+" : "-"}${tx.quantity}  ${isIn ? s.txStockIn : s.txStockOut}',
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isIn ? AppColors.secondary : AppColors.tertiary,
                  ),
                ),
                if (tx.note != null && tx.note!.isNotEmpty)
                  Text(
                    tx.note!,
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                s.formatDateShort(tx.timestamp),
                style: TextStyle(
                  fontFamily: AppTextStyles.bodyFont,
                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                  fontSize: 11,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Text(
                _sourceLabel(),
                style: TextStyle(
                  fontFamily: AppTextStyles.bodyFont,
                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                  fontSize: 10,
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
