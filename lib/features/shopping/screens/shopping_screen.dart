import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/shopping_list_item.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/repositories/mock_repository.dart';
import 'package:home_management_app/widgets/nav_drawer.dart';

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref.watch(l10nProvider));
    final items = ref.watch(shoppingListProvider);
    final repo = MockRepository();
    final pendingItems = items.where((i) => !i.purchased).toList();
    final purchasedItems = items.where((i) => i.purchased).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      drawer: const NavDrawer(),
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
                        IconButton(
                          onPressed: () => Scaffold.of(context).openDrawer(),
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
                          '${s.shoppingTitle}',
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
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.shoppingTitle,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.shoppingAwaiting(pendingItems.length),
                      style: TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: AppTextStyles.bodyFontFallback,
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          final controller = TextEditingController();
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              title: Text(s.shoppingAddManual),
                              content: TextField(
                                controller: controller,
                                decoration: InputDecoration(
                                  hintText: s.addItemNameHint,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(),
                                  child: Text(s.shoppingCancel),
                                ),
                                TextButton(
                                  onPressed: () {
                                    if (controller.text.trim().isNotEmpty) {
                                      ref
                                          .read(shoppingListProvider.notifier)
                                          .addItem(
                                            ShoppingListItem(
                                              listId: const Uuid().v4(),
                                              familyId: 'family_vance',
                                              itemName: controller.text.trim(),
                                              quantity: 1,
                                              addedBy: 'user_eleanor',
                                              createdAt: DateTime.now(),
                                            ),
                                          );
                                    }
                                    Navigator.of(ctx).pop();
                                  },
                                  child: Text(s.shoppingAddManual),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.shadow.withValues(alpha: 0.12),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              s.shoppingAddManual,
                              style: TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
                                fontFamilyFallback:
                                    AppTextStyles.bodyFontFallback,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            _showComingSoon(context, s.detailComingSoonMsg),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(
                              s.shoppingAutoAdd,
                              style: TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
                                fontFamilyFallback:
                                    AppTextStyles.bodyFontFallback,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AppColors.onSecondary,
                              ),
                            ),
                          ),
                        ),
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
                  s.shoppingCurrentRequirements,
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
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = pendingItems[index];
                  final addedByName = repo.getMemberName(item.addedBy);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ShoppingCheckItem(
                      item: item,
                      addedByName: addedByName,
                      repo: repo,
                      s: s,
                    ),
                  );
                }, childCount: pendingItems.length),
              ),
            ),
            if (purchasedItems.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                  child: Text(
                    s.shoppingProcuredArchived,
                    style: TextStyle(
                      fontFamily: AppTextStyles.headlineFont,
                      fontFamilyFallback: AppTextStyles.headlineFontFallback,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            if (purchasedItems.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = purchasedItems[index];
                    final addedByName = repo.getMemberName(item.addedBy);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Opacity(
                        opacity: 0.5,
                        child: _ShoppingCheckItem(
                          item: item,
                          addedByName: addedByName,
                          repo: repo,
                          isCompleted: true,
                          s: s,
                        ),
                      ),
                    );
                  }, childCount: purchasedItems.length),
                ),
              ),
            if (purchasedItems.isEmpty)
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTextStyles.headlineFont,
            fontFamilyFallback: AppTextStyles.headlineFontFallback,
            fontSize: 18,
            fontStyle: FontStyle.italic,
            color: AppColors.primary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _ShoppingCheckItem extends ConsumerStatefulWidget {
  final ShoppingListItem item;
  final String addedByName;
  final MockRepository repo;
  final bool isCompleted;
  final S s;

  const _ShoppingCheckItem({
    required this.item,
    required this.addedByName,
    required this.repo,
    this.isCompleted = false,
    required this.s,
  });

  @override
  ConsumerState<_ShoppingCheckItem> createState() => _ShoppingCheckItemState();
}

class _ShoppingCheckItemState extends ConsumerState<_ShoppingCheckItem> {
  late bool _checked;

  @override
  void initState() {
    super.initState();
    _checked = widget.isCompleted;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _checked = !_checked;
        });
        ref
            .read(shoppingListProvider.notifier)
            .togglePurchased(widget.item.listId);
      },
      onLongPress: () {
        _showDeleteConfirm(context);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _checked
                      ? AppColors.secondary
                      : AppColors.outlineVariant,
                  width: 2,
                ),
                color: _checked ? AppColors.secondary : Colors.transparent,
              ),
              child: _checked
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: AppColors.onPrimary,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item.itemName,
                    style: TextStyle(
                      fontFamily: AppTextStyles.headlineFont,
                      fontFamilyFallback: AppTextStyles.headlineFontFallback,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      decoration: _checked ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${widget.s.shoppingQty}: ${widget.item.quantity}',
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.addedByName,
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
                            fontFamilyFallback: AppTextStyles.bodyFontFallback,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _showDeleteConfirm(context),
              icon: const Icon(
                Icons.delete_outline,
                size: 18,
                color: AppColors.onSurfaceVariant,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(widget.s.shoppingDeleteTitle),
        content: Text(widget.s.shoppingDeleteConfirm(widget.item.itemName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(widget.s.shoppingCancel),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(shoppingListProvider.notifier)
                  .removeItem(widget.item.listId);
              Navigator.of(ctx).pop();
            },
            child: Text(widget.s.shoppingDelete),
          ),
        ],
      ),
    );
  }
}
