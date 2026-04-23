import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/motion.dart';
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
  String? _selectedParent;
  String? _selectedSub;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));
    final itemsAsync = ref.watch(itemsNotifierProvider);

    final allItems = itemsAsync.when(
      data: (items) => items,
      loading: () => <Item>[],
      error: (_, _) => <Item>[],
    );

    // Filter items
    var filtered = allItems;
    if (_selectedParent != null) {
      if (_selectedSub != null) {
        filtered = filtered.where((i) => i.category == _selectedSub).toList();
      } else {
        filtered = filtered
            .where(
                (i) => CategoryGroup.parentKeyOf(i.category) == _selectedParent)
            .toList();
      }
    }
    if (_searchQuery.isNotEmpty) {
      filtered = searchItemsByQuery(filtered, _searchQuery, s);
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: AppShadows.soft,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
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
                  const SizedBox(height: 12),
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
                        color: const Color(0x4D4A6741),
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.onSurfaceVariant,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: AppRadii.smallBorder,
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  _CategorySidebar(
                    selectedParent: _selectedParent,
                    selectedSub: _selectedSub,
                    s: s,
                    onSelectParent: (key) => setState(() {
                      if (_selectedParent == key) {
                        _selectedParent = null;
                        _selectedSub = null;
                      } else {
                        _selectedParent = key;
                        _selectedSub = null;
                      }
                    }),
                    onSelectSub: (key) => setState(() {
                      _selectedSub = key;
                    }),
                  ),
                  Container(
                    width: 1,
                    color: AppColors.outlineVariant.withValues(alpha: 0.3),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: AppDurations.standard,
                      reverseDuration: AppDurations.quick,
                      switchInCurve: AppCurves.standard,
                      switchOutCurve: AppCurves.accelerate,
                      transitionBuilder: (child, animation) {
                        final fade = CurvedAnimation(parent: animation, curve: AppCurves.standard);
                        final slide = Tween<Offset>(
                          begin: const Offset(0.02, 0),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(parent: animation, curve: AppCurves.decelerate));
                        return FadeTransition(
                          opacity: fade,
                          child: SlideTransition(position: slide, child: child),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey('${_selectedParent ?? 'all'}-${_selectedSub ?? 'all'}-$_searchQuery-${filtered.length}-${itemsAsync.isLoading}-${itemsAsync.hasError}'),
                        child: _buildItemList(itemsAsync, filtered, s),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: SizedBox(
        width: 64,
        height: 64,
        child: FloatingActionButton(
          onPressed: () => context.push('${AppRoutes.addItem}?import=1'),
          backgroundColor: AppColors.primary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.mediumBorder,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.camera_alt,
                size: 24,
                color: AppColors.onPrimary,
              ),
              const SizedBox(height: 2),
              Text(
                s.homeAiImport,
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

  Widget _buildItemList(
      AsyncValue<List<Item>> itemsAsync, List<Item> filtered, S s) {
    return itemsAsync.when(
      data: (_) {
        if (filtered.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 64,
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  s.inventoryEmpty,
                  style: TextStyle(
                    fontFamily: AppTextStyles.headlineFont,
                    fontFamilyFallback: AppTextStyles.headlineFontFallback,
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color:
                        AppColors.onSurfaceVariant.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final item = filtered[index];
            return TweenAnimationBuilder<double>(
              key: ValueKey(item.itemId),
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 180 + (index * 28).clamp(0, 140)),
              curve: AppCurves.standard,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset((1 - value) * 10, 0),
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Slidable(
                  key: ValueKey(item.itemId),
                  endActionPane: ActionPane(
                    motion: const ScrollMotion(),
                    children: [
                      SlidableAction(
                        onPressed: (_) => _showEditDialog(context, item),
                        backgroundColor: AppColors.secondaryFixed,
                        foregroundColor: AppColors.onSecondaryFixedVariant,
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
                    onTap: () => context.push(
                      AppRoutes.itemDetail
                          .replaceAll(':itemId', item.itemId),
                    ),
                    onQuickConsume: item.quantity > 0 ? () async {
                      final s = S(ref.read(l10nProvider));
                      final result = await ref.read(itemsNotifierProvider.notifier)
                          .consumeItem(item.itemId);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).clearSnackBars();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${item.name} -1 ${s.inventoryQuickConsume}'),
                          backgroundColor: AppColors.secondary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: AppRadii.smallBorder),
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
                    } : null,
                    onQuickAdd: () async {
                      final s = S(ref.read(l10nProvider));
                      final addItem = item.copyWith(
                        quantity: 1,
                        updatedAt: DateTime.now(),
                      );
                      await ref.read(itemsNotifierProvider.notifier).addItem(addItem);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).clearSnackBars();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${item.name} +1 ${s.inventoryQuickAdd}'),
                          backgroundColor: AppColors.secondary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: AppRadii.smallBorder),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(s.commonErrorWithDetails(e))),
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
    context.push(AppRoutes.editItem.replaceAll(':itemId', item.itemId));
  }
}

/// Left sidebar with expandable parent → subcategory accordion
class _CategorySidebar extends StatelessWidget {
  final String? selectedParent;
  final String? selectedSub;
  final S s;
  final ValueChanged<String?> onSelectParent;
  final ValueChanged<String?> onSelectSub;

  const _CategorySidebar({
    required this.selectedParent,
    required this.selectedSub,
    required this.s,
    required this.onSelectParent,
    required this.onSelectSub,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      child: Container(
        color: AppColors.surfaceContainerLow,
        child: ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 100),
          children: [
            _ParentItem(
              label: s.inventoryAll,
              isSelected: selectedParent == null,
              onTap: () => onSelectParent(null),
            ),
            for (final group in categoryGroups) ...[
              _ParentItem(
                label: s.category(group.key),
                isSelected: selectedParent == group.key,
                isExpanded: selectedParent == group.key,
                onTap: () => onSelectParent(group.key),
              ),
              AnimatedSize(
                duration: AppDurations.standard,
                curve: AppCurves.standard,
                alignment: Alignment.topCenter,
                child: selectedParent == group.key
                    ? Column(
                        children: [
                          for (final sub in group.children)
                            _SubItem(
                              label: s.category(sub.key),
                              isSelected: selectedSub == sub.key,
                              onTap: () => onSelectSub(
                                selectedSub == sub.key ? null : sub.key,
                              ),
                            ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ParentItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isExpanded;
  final VoidCallback onTap;

  const _ParentItem({
    required this.label,
    required this.isSelected,
    this.isExpanded = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.standard,
        curve: AppCurves.standard,
        height: 52,
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 3,
            ),
          ),
          color: isSelected
              ? AppColors.surface.withValues(alpha: 0.6)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: AnimatedDefaultTextStyle(
                    duration: AppDurations.standard,
                    curve: AppCurves.standard,
                    style: TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontFamilyFallback: AppTextStyles.bodyFontFallback,
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                      height: 1.3,
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
            AnimatedRotation(
              turns: isExpanded ? 0.5 : 0,
              duration: AppDurations.standard,
              curve: AppCurves.emphasized,
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.standard,
        curve: AppCurves.standard,
        height: 40,
        color: isSelected
            ? AppColors.secondaryFixed.withValues(alpha: 0.5)
            : AppColors.surface.withValues(alpha: 0.3),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        child: AnimatedDefaultTextStyle(
          duration: AppDurations.standard,
          curve: AppCurves.standard,
          style: TextStyle(
            fontFamily: AppTextStyles.bodyFont,
            fontFamilyFallback: AppTextStyles.bodyFontFallback,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
            color: isSelected
                ? AppColors.onSecondaryFixedVariant
                : AppColors.onSurfaceVariant.withValues(alpha: 0.8),
            height: 1.2,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
