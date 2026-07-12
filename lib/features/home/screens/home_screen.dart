import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/motion.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/widgets/item_emoji_icon.dart';
import 'package:home_management_app/widgets/progress_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _expandExpiring = false;
  bool _expandLowStock = false;
  bool _expandValue = false;
  bool _showEntrance = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _showEntrance = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));
    final allItems = ref.watch(allItemsProvider);
    final allItemList = allItems.value ?? <Item>[];
    final currentUserAvatar = ref.watch(currentUserAvatarProvider);
    final currentUserName = ref.watch(currentUserNameProvider);

    final expiringItems = allItemList.where((i) => i.isExpiringSoon || i.isExpired).toList()
      ..sort((a, b) {
        if (a.expireDate == null) return 1;
        if (b.expireDate == null) return -1;
        return a.expireDate!.compareTo(b.expireDate!);
      });
    final lowStockItems = allItemList.where((i) => i.isLowStock).toList();
    final valuableItems = allItemList
        .where((i) => i.price != null && i.price! > 0 && i.daysOwned > 0)
        .toList()
      ..sort((a, b) => b.price!.compareTo(a.price!));
    final healthyCount = allItemList.where((i) => !i.isLowStock && !i.isExpired && !i.isExpiringSoon).length;
    final healthyRate = allItemList.isEmpty ? 0 : ((healthyCount / allItemList.length) * 100).round();

    final anyExpanded = _expandExpiring || _expandLowStock || _expandValue;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _EntranceSection(
                    visible: _showEntrance,
                    offsetY: 20,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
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
                              _HomeAvatarButton(
                                avatarPath: currentUserAvatar,
                                displayName: currentUserName,
                                onTap: () => context.go(AppRoutes.profile),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _EntranceSection(
                    visible: _showEntrance,
                    offsetY: 24,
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
                ),
                SliverToBoxAdapter(
                  child: _EntranceSection(
                    visible: _showEntrance,
                    offsetY: 28,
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
                              onTap: () => context.push('${AppRoutes.addItem}?import=1'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickActionCard(
                              key: const Key('home_manual_add_action'),
                              icon: Icons.edit_note,
                              label: s.homeAddItem,
                              backgroundColor: AppColors.surfaceContainerHigh,
                              iconColor: AppColors.primary,
                              onTap: () => context.push(AppRoutes.addItem),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _EntranceSection(
                    visible: _showEntrance,
                    offsetY: 32,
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
                ),
                if (expiringItems.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                      child: AnimatedSize(
                        duration: AppDurations.standard,
                        curve: AppCurves.standard,
                        child: _EmptyStateCard(s: s),
                      ),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = expiringItems[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _AnimatedSectionItem(
                            index: index,
                            child: _AlertItemRow(item: item, s: s),
                          ),
                        );
                      }, childCount: _expandExpiring ? expiringItems.length : expiringItems.length.clamp(0, 4)),
                    ),
                  ),
                  if (expiringItems.length > 4)
                    SliverToBoxAdapter(
                      child: _ExpandToggle(
                        expanded: _expandExpiring,
                        onTap: () => setState(() => _expandExpiring = !_expandExpiring),
                      ),
                    ),
                ],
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
                      child: AnimatedSize(
                        duration: AppDurations.standard,
                        curve: AppCurves.standard,
                        child: _EmptyStateCard(s: s),
                      ),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = lowStockItems[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _AnimatedSectionItem(
                            index: index,
                            child: _AlertItemRow(item: item, s: s),
                          ),
                        );
                      }, childCount: _expandLowStock ? lowStockItems.length : lowStockItems.length.clamp(0, 4)),
                    ),
                  ),
                  if (lowStockItems.length > 4)
                    SliverToBoxAdapter(
                      child: _ExpandToggle(
                        expanded: _expandLowStock,
                        onTap: () => setState(() => _expandLowStock = !_expandLowStock),
                      ),
                    ),
                ],
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          s.homeGreatValue,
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
                          valuableItems.isEmpty ? s.dashPlaceholder : s.homeGreatValueCount(valuableItems.length),
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
                            fontFamilyFallback: AppTextStyles.bodyFontFallback,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (valuableItems.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                      child: AnimatedSize(
                        duration: AppDurations.standard,
                        curve: AppCurves.standard,
                        child: _EmptyStateCard(s: s),
                      ),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = valuableItems[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _AnimatedSectionItem(
                            index: index,
                            child: _ValueItemRow(item: item, s: s),
                          ),
                        );
                      }, childCount: _expandValue ? valuableItems.length : valuableItems.length.clamp(0, 4)),
                    ),
                  ),
                  if (valuableItems.length > 4)
                    SliverToBoxAdapter(
                      child: _ExpandToggle(
                        expanded: _expandValue,
                        onTap: () => setState(() => _expandValue = !_expandValue),
                      ),
                    ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
            if (anyExpanded)
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: AnimatedSlide(
                    duration: AppDurations.standard,
                    curve: AppCurves.emphasized,
                    offset: anyExpanded ? Offset.zero : const Offset(0, 0.2),
                    child: AnimatedOpacity(
                      duration: AppDurations.quick,
                      curve: AppCurves.standard,
                      opacity: anyExpanded ? 1 : 0,
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _expandExpiring = false;
                          _expandLowStock = false;
                          _expandValue = false;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: AppRadii.pillBorder,
                            boxShadow: AppShadows.soft,
                          ),
                          child: const Icon(
                            Icons.keyboard_double_arrow_up,
                            size: 20,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
        ),
      ),
    );
  }
}

class _AnimatedSectionItem extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedSectionItem({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 180 + (index * 35).clamp(0, 160)),
      curve: AppCurves.standard,
      builder: (context, value, animatedChild) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: animatedChild,
          ),
        );
      },
      child: child,
    );
  }
}

class _EntranceSection extends StatelessWidget {
  final bool visible;
  final double offsetY;
  final Widget child;

  const _EntranceSection({
    required this.visible,
    required this.offsetY,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      duration: AppDurations.emphasized,
      curve: AppCurves.decelerate,
      offset: visible ? Offset.zero : Offset(0, offsetY / 100),
      child: AnimatedOpacity(
        duration: AppDurations.standard,
        curve: AppCurves.standard,
        opacity: visible ? 1 : 0,
        child: child,
      ),
    );
  }
}

class _HomeAvatarButton extends StatelessWidget {
  final String? avatarPath;
  final String displayName;
  final VoidCallback onTap;

  const _HomeAvatarButton({
    required this.avatarPath,
    required this.displayName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedPath = avatarPath?.trim();
    final hasAvatar = normalizedPath != null && normalizedPath.isNotEmpty;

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
        clipBehavior: Clip.antiAlias,
        child: hasAvatar
            ? (normalizedPath.startsWith('http')
                  ? Image.network(
                      normalizedPath,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _HomeAvatarFallback(displayName: displayName),
                    )
                  : Image.file(
                      File(normalizedPath),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _HomeAvatarFallback(displayName: displayName),
                    ))
            : _HomeAvatarFallback(displayName: displayName),
      ),
    );
  }
}

class _HomeAvatarFallback extends StatelessWidget {
  final String displayName;

  const _HomeAvatarFallback({required this.displayName});

  @override
  Widget build(BuildContext context) {
    final trimmed = displayName.trim();
    final initial = trimmed.isEmpty ? 'U' : trimmed.characters.first.toUpperCase();

    return Center(
      child: Text(
        initial,
        style: TextStyle(
          fontFamily: AppTextStyles.headlineFont,
          fontFamilyFallback: AppTextStyles.headlineFontFallback,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleActionButton({required this.icon, required this.onTap});

  @override
  State<_CircleActionButton> createState() => _CircleActionButtonState();
}

class _CircleActionButtonState extends State<_CircleActionButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: AppDurations.quick,
        curve: AppCurves.emphasized,
        child: AnimatedContainer(
          duration: AppDurations.standard,
          curve: AppCurves.standard,
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHighest,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withValues(alpha: _pressed ? 0.18 : 0.1),
              width: 2,
            ),
          ),
          child: Icon(
            widget.icon,
            size: 20,
            color: AppColors.onSurfaceVariant,
          ),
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

class _QuickActionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color iconColor;
  final Color? textColor;
  final VoidCallback onTap;

  const _QuickActionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.iconColor,
    this.textColor,
    required this.onTap,
  });

  @override
  State<_QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<_QuickActionCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final elevated = widget.backgroundColor == AppColors.primary;

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: AppDurations.quick,
        curve: AppCurves.emphasized,
        child: AnimatedContainer(
          duration: AppDurations.standard,
          curve: AppCurves.standard,
          padding: EdgeInsets.symmetric(vertical: _pressed ? 14 : 16),
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: AppRadii.mediumBorder,
            boxShadow: elevated ? (_pressed ? AppShadows.soft : AppShadows.floating) : null,
          ),
          child: Column(
            children: [
              AnimatedSlide(
                duration: AppDurations.standard,
                curve: AppCurves.emphasized,
                offset: _pressed ? const Offset(0, 0.03) : Offset.zero,
                child: Icon(widget.icon, size: 24, color: widget.iconColor),
              ),
              const SizedBox(height: 4),
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: AppTextStyles.bodyFont,
                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: widget.textColor,
                ),
              ),
            ],
          ),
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
      onTap: () => context.push(AppRoutes.itemDetail.replaceAll(':itemId', item.itemId)),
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
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppProgressBar(
                          value: isExpiryAlert ? item.expirationProgress : item.stockPercentage,
                          height: 4,
                        ),
                      ),
                    ],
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

class _ValueItemRow extends StatelessWidget {
  final Item item;
  final S s;

  const _ValueItemRow({required this.item, required this.s});

  @override
  Widget build(BuildContext context) {
    final dailyCost = item.dailyCost;

    return GestureDetector(
      onTap: () => context.push(AppRoutes.itemDetail.replaceAll(':itemId', item.itemId)),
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
                      Text(
                        '¥${item.price!.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.homeDaysOwned(item.daysOwned),
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 10,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      if (dailyCost != null)
                        Text(
                          '¥${dailyCost.toStringAsFixed(2)}${s.homePerDay}',
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
                            fontFamilyFallback: AppTextStyles.bodyFontFallback,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary,
                          ),
                        ),
                    ],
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

class _ExpandToggle extends StatelessWidget {
  final bool expanded;
  final VoidCallback onTap;

  const _ExpandToggle({required this.expanded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Center(
          child: Icon(
            expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            size: 24,
            color: AppColors.onSurfaceVariant,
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
