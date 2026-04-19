import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/widgets/item_emoji_icon.dart';
import 'package:home_management_app/widgets/progress_bar.dart';

class ItemCard extends ConsumerWidget {
  final Item item;
  final VoidCallback? onTap;
  final VoidCallback? onQuickConsume;
  final VoidCallback? onQuickAdd;

  const ItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.onQuickConsume,
    this.onQuickAdd,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = S(ref.watch(l10nProvider));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withValues(alpha: 0.02),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                      ? (item.imageUrl!.startsWith('http')
                            ? Image.network(
                                item.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    ItemEmojiIcon(name: item.name, category: item.category, size: 64),
                              )
                            : Image.file(
                                File(item.imageUrl!),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    ItemEmojiIcon(name: item.name, category: item.category, size: 64),
                              ))
                      : ItemEmojiIcon(name: item.name, category: item.category, size: 64),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: TextStyle(
                                fontFamily: AppTextStyles.headlineFont,
                                fontFamilyFallback:
                                    AppTextStyles.headlineFontFallback,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (item.isExpired)
                            _StatusBadge(
                              label: l10n.cardExpired,
                              color: AppColors.error.withValues(alpha: 0.15),
                              textColor: AppColors.error,
                            )
                          else if (item.isExpiringSoon)
                            _StatusBadge(
                              label: l10n.cardExpiresSoon,
                              color: AppColors.tertiary.withValues(alpha: 0.15),
                              textColor: AppColors.tertiary,
                            )
                          else if (item.isLowStock)
                            _StatusBadge(
                              label: l10n.cardLowStock,
                              color: AppColors.tertiary.withValues(alpha: 0.15),
                              textColor: AppColors.tertiary,
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.brand.isNotEmpty
                            ? '${item.brand} · ${l10n.category(item.category)}'
                            : l10n.category(item.category),
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.place_outlined,
                            size: 13,
                            color: AppColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            l10n.location(item.location),
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback:
                                  AppTextStyles.bodyFontFallback,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // ── Quick ± buttons + stock bar ──
            Row(
              children: [
                if (onQuickConsume != null || onQuickAdd != null) ...[
                  _QuickButton(
                    icon: Icons.remove,
                    onTap: item.quantity > 0 ? onQuickConsume : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '${item.quantity}',
                      style: TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: AppTextStyles.bodyFontFallback,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  _QuickButton(
                    icon: Icons.add,
                    onTap: onQuickAdd,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: _ProgressSection(
                    label: l10n.cardStock,
                    value: item.stockPercentage,
                    detail: '${item.quantity}/${item.maxQuantity} ${l10n.unit(item.unit)}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (item.isPerishable)
              _ProgressSection(
                label: l10n.cardExpires,
                value: item.expirationProgress,
                detail: item.expireDate != null
                    ? '${l10n.cardExpiryPrefix}. ${l10n.formatDate(item.expireDate!)}'
                    : l10n.cardNoExpiryDate,
                isExpiration: true,
              )
            else
              _DailyCostLine(item: item),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? textColor;

  const _StatusBadge({
    required this.label,
    required this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppTextStyles.bodyFont,
          fontFamilyFallback: AppTextStyles.bodyFontFallback,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: textColor,
        ),
      ),
    );
  }
}

class _DailyCostLine extends ConsumerWidget {
  final Item item;

  const _DailyCostLine({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = S(ref.watch(l10nProvider));
    final dailyCost = item.dailyCost;
    final daysOwned = item.daysOwned;

    String text;
    if (dailyCost != null) {
      text = '¥${dailyCost.toStringAsFixed(2)}${l10n.cardPerDay} (${l10n.cardDaysOwned(daysOwned)})  ${l10n.cardPurchasePrice}¥${item.price!.toStringAsFixed(2)}';
    } else if (item.price == null) {
      text = l10n.cardNoPriceRecorded;
    } else {
      text = '${l10n.cardPurchasePrice}¥${item.price!.toStringAsFixed(2)} · ${l10n.cardAddedToday}';
    }

    return Text(
      text,
      style: TextStyle(
        fontFamily: AppTextStyles.bodyFont,
        fontFamilyFallback: AppTextStyles.bodyFontFallback,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurfaceVariant,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _ProgressSection extends StatelessWidget {
  final String label;
  final double value;
  final String detail;
  final bool isExpiration;

  const _ProgressSection({
    required this.label,
    required this.value,
    required this.detail,
    this.isExpiration = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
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
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            Text(
              detail,
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AppProgressBar(value: value, height: isExpiration ? 6 : 8),
      ],
    );
  }
}

class _QuickButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _QuickButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: onTap != null
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: onTap != null ? AppColors.primary : AppColors.onSurfaceVariant.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
