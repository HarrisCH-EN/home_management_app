import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/widgets/progress_bar.dart';

class ItemCard extends ConsumerWidget {
  final Item item;
  final VoidCallback? onTap;

  const ItemCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = S(ref.watch(l10nProvider));
    final memberNames = ref.watch(memberNameByIdProvider);
    final addedByName = memberNames[item.addedBy] ?? item.addedBy;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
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
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                      ? (item.imageUrl!.startsWith('http')
                            ? Image.network(
                                item.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const _PlaceholderIcon(),
                              )
                            : Image.file(
                                File(item.imageUrl!),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const _PlaceholderIcon(),
                              ))
                      : const _PlaceholderIcon(),
                ),
                const SizedBox(width: 16),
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
                                fontSize: 20,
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
                              color: AppColors.tertiary,
                            )
                          else if (item.isExpiringSoon)
                            _StatusBadge(
                              label: l10n.cardExpiresSoon,
                              color: AppColors.error,
                              textColor: Colors.white,
                            )
                          else if (item.isLowStock)
                            _StatusBadge(
                              label: l10n.cardLowStock,
                              color: AppColors.tertiary,
                            )
                          else
                            _StatusBadge(
                              label: l10n.cardHealthy,
                              color: AppColors.secondaryContainer,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.location(item.location),
                        style: TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
                          fontFamilyFallback:
                              AppTextStyles.headlineFontFallback,
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: AppColors.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerHighest,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 14,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${l10n.cardAddedBy} $addedByName',
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback:
                                  AppTextStyles.bodyFontFallback,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ProgressSection(
              label: l10n.cardStock,
              value: item.stockPercentage,
              detail: '${item.quantity}/${item.maxQuantity} ${l10n.unit(item.unit)}',
            ),
            const SizedBox(height: 16),
            _ProgressSection(
              label: l10n.cardExpires,
              value: item.expirationProgress,
              detail: item.expireDate != null
                  ? '${l10n.cardExpiryPrefix}. ${l10n.formatDate(item.expireDate!)}'
                  : l10n.cardNoExpiryDate,
              isExpiration: true,
            ),
            if (item.price != null) ...[
              const SizedBox(height: 12),
              _PriceLine(price: item.price!),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlaceholderIcon extends StatelessWidget {
  const _PlaceholderIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceContainerHighest,
      child: const Icon(
        Icons.inventory_2,
        color: AppColors.onSurfaceVariant,
        size: 32,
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

class _PriceLine extends ConsumerWidget {
  final double price;

  const _PriceLine({required this.price});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = S(ref.watch(l10nProvider));
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l10n.cardPrice,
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
          '¥${price.toStringAsFixed(2)}',
          style: TextStyle(
            fontFamily: AppTextStyles.headlineFont,
            fontFamilyFallback: AppTextStyles.headlineFontFallback,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ],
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
