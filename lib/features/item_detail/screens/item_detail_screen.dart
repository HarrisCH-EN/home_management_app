import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/widgets/progress_bar.dart';

class ItemDetailScreen extends ConsumerWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemAsync = ref.watch(itemByIdProvider(itemId));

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
                    const Text(
                      'Item not found',
                      style: TextStyle(fontFamily: AppTextStyles.bodyFont),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go(AppRoutes.inventory),
                      child: const Text('Back to Inventory'),
                    ),
                  ],
                ),
              );
            }
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.primary,
                          ),
                        ),
                        const Text(
                          'Pantry Archive',
                          style: TextStyle(
                            fontFamily: AppTextStyles.headlineFont,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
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
                                    child: item.imageUrl != null
                                        ? Image.network(
                                            item.imageUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const Center(
                                                  child: Icon(
                                                    Icons.inventory_2,
                                                    size: 64,
                                                    color: AppColors
                                                        .onSurfaceVariant,
                                                  ),
                                                ),
                                          )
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
                                    '${(item.stockPercentage * 100).toInt()}% Stocked',
                                    style: const TextStyle(
                                      fontFamily: AppTextStyles.bodyFont,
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
                                      item.category,
                                      style: const TextStyle(
                                        fontFamily: AppTextStyles.bodyFont,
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
                                    style: const TextStyle(
                                      fontFamily: AppTextStyles.bodyFont,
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
                                style: const TextStyle(
                                  fontFamily: AppTextStyles.headlineFont,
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
                                    : 'Unknown Brand',
                                style: const TextStyle(
                                  fontFamily: AppTextStyles.headlineFont,
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.primaryContainer,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _StatGrid(item: item),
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
                            label: 'Use 1 Item',
                            backgroundColor: AppColors.primary,
                            textColor: AppColors.onPrimary,
                            onTap: () {
                              ref
                                  .read(itemsNotifierProvider.notifier)
                                  .useOneItem(item.itemId);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ActionButton(
                            label: 'Add to List',
                            backgroundColor: AppColors.secondary,
                            textColor: AppColors.onSecondary,
                            onTap: () => _showComingSoon(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ActionButton(
                            label: 'Edit',
                            backgroundColor: Colors.transparent,
                            textColor: AppColors.primary,
                            borderColor: AppColors.outlineVariant,
                            onTap: () => _showComingSoon(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                    child: const Text(
                      'Vital Statistics',
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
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
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Stock Level',
                            value:
                                '${item.quantity}/${item.maxQuantity} ${item.unit}',
                            progress: item.stockPercentage,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Freshness Lock',
                            value: item.expireDate != null
                                ? '${item.daysUntilExpiry > 0 ? item.daysUntilExpiry : 0} days left'
                                : 'No expiry',
                            progress: item.expirationProgress,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                    child: const Text(
                      'Curator Info',
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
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
                            child: const Center(
                              child: Text(
                                'E',
                                style: TextStyle(
                                  fontFamily: AppTextStyles.headlineFont,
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
                                const Text(
                                  'Eleanor Vance',
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.headlineFont,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  'Added ${_formatDate(item.createdAt)}',
                                  style: const TextStyle(
                                    fontFamily: AppTextStyles.bodyFont,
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
                    child: const Text(
                      'Usage History',
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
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
                        action: 'Item registered',
                        date: _formatDate(item.createdAt),
                        location: item.location,
                      ),
                      _HistoryEntry(
                        icon: Icons.visibility,
                        iconColor: AppColors.primary,
                        action: 'Stock checked',
                        date: _formatDate(item.updatedAt),
                        location: item.location,
                      ),
                      _HistoryEntry(
                        icon: Icons.edit,
                        iconColor: AppColors.tertiary,
                        action: 'Details updated',
                        date: _formatDate(item.updatedAt),
                        location: item.location,
                      ),
                      TextButton(
                        onPressed: () => _showComingSoon(context),
                        child: const Text('View Full Ledger'),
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

  void _showComingSoon(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('开发中'),
        content: const Text('此功能正在开发中，敬请期待。'),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text('好的')),
        ],
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  final dynamic item;
  const _StatGrid({this.item});

  @override
  Widget build(BuildContext context) {
    if (item == null) return const SizedBox.shrink();
    return Column(
      children: [
        Row(
          children: [
            _StatItem(
              label: 'Quantity',
              value: '${item.quantity} ${item.unit}',
            ),
            const SizedBox(width: 8),
            _StatItem(label: 'Location', value: item.location),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _StatItem(label: 'Status', value: item.status),
            const SizedBox(width: 8),
            _StatItem(
              label: 'Expires',
              value: item.expireDate != null
                  ? _formatDate(item.expireDate)
                  : 'N/A',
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
              style: const TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontFamily: AppTextStyles.bodyFont,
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
            style: const TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: AppTextStyles.headlineFont,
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
                  style: const TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  '$date · $location',
                  style: const TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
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
