import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/models/shopping_list_item.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/widgets/nav_drawer.dart';

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref.watch(l10nProvider));
    final items = ref.watch(shoppingListProvider);
    final memberNames = ref.watch(memberNameByIdProvider);
    final currentFamilyId = ref.watch(currentFamilyIdProvider);
    final currentUserId = ref.watch(currentUserIdProvider);
    final pendingItems = items.where((i) => !i.purchased).toList();
    final purchasedItems = items.where((i) => i.purchased).toList();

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
                          s.shoppingTitle,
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
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => _InventoryPickerSheet(
                              s: s,
                              currentFamilyId: currentFamilyId,
                              currentUserId: currentUserId,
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
                        onTap: () {
                          final allItemList = ref.read(allItemsProvider).valueOrNull ?? <Item>[];
                          final existingNames = ref
                              .read(shoppingListProvider)
                              .map((i) => i.itemName.toLowerCase())
                              .toSet();
                          final lowStockToAdd = allItemList
                              .where((i) => i.isLowStock && !existingNames.contains(i.name.toLowerCase()))
                              .toList();

                          if (lowStockToAdd.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(s.shoppingAutoAddNone),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                            return;
                          }

                          final newItems = lowStockToAdd.map((item) => ShoppingListItem(
                            listId: const Uuid().v4(),
                            familyId: currentFamilyId,
                            itemName: item.name,
                            quantity: 1,
                            addedBy: currentUserId,
                            createdAt: DateTime.now(),
                          )).toList();

                          ref.read(shoppingListProvider.notifier).addItems(newItems);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(s.shoppingAutoAddResult(newItems.length)),
                              backgroundColor: AppColors.secondary,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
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
            if (items.isEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 100),
                  child: _ShoppingEmptyState(s: s),
                ),
              ),
            ] else ...[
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
                  final addedByName =
                      memberNames[item.addedBy] ?? item.addedBy;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ShoppingCheckItem(
                      item: item,
                      addedByName: addedByName,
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
                    final addedByName =
                        memberNames[item.addedBy] ?? item.addedBy;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Opacity(
                        opacity: 0.5,
                        child: _ShoppingCheckItem(
                          item: item,
                          addedByName: addedByName,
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
          ],
        ),
      ),
    );
  }
}

class _ShoppingEmptyState extends StatelessWidget {
  final S s;

  const _ShoppingEmptyState({required this.s});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 48,
            color: AppColors.secondary.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          Text(
            s.shoppingEmptyTitle,
            style: TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: AppTextStyles.headlineFontFallback,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.shoppingEmptyHint,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 13,
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _InventoryPickerSheet extends ConsumerStatefulWidget {
  final S s;
  final String currentFamilyId;
  final String currentUserId;

  const _InventoryPickerSheet({
    required this.s,
    required this.currentFamilyId,
    required this.currentUserId,
  });

  @override
  ConsumerState<_InventoryPickerSheet> createState() => _InventoryPickerSheetState();
}

class _InventoryPickerSheetState extends ConsumerState<_InventoryPickerSheet> {
  final Set<String> _selectedItemIds = {};
  String _searchQuery = '';

  int _expiryPriority(Item item) {
    if (item.isExpired) return 0;
    if (item.isExpiringSoon) return 1;
    return 2;
  }

  List<Item> _sortAndFilter(List<Item> items) {
    var sorted = List<Item>.from(items);
    sorted.sort((a, b) {
      final pa = _expiryPriority(a);
      final pb = _expiryPriority(b);
      if (pa != pb) return pa.compareTo(pb);
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      sorted = sorted.where((i) => i.name.toLowerCase().contains(query)).toList();
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final allItems = ref.watch(allItemsProvider);
    final shoppingItems = ref.watch(shoppingListProvider);
    final pendingNames = shoppingItems
        .where((i) => !i.purchased)
        .map((i) => i.itemName.toLowerCase())
        .toSet();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.shoppingSelectFromInventory,
                    style: TextStyle(
                      fontFamily: AppTextStyles.headlineFont,
                      fontFamilyFallback: AppTextStyles.headlineFontFallback,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: s.shoppingSearchInventory,
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: TextStyle(
                  fontFamily: AppTextStyles.bodyFont,
                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                  fontSize: 14,
                ),
              ),
            ),
            if (_selectedItemIds.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    s.shoppingSelectedCount(_selectedItemIds.length),
                    style: TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontFamilyFallback: AppTextStyles.bodyFontFallback,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: allItems.when(
                data: (itemList) {
                  final sorted = _sortAndFilter(itemList);
                  if (sorted.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 48,
                            color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _searchQuery.isNotEmpty ? s.searchEmpty : s.shoppingInventoryEmpty,
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback: AppTextStyles.bodyFontFallback,
                              fontSize: 14,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: sorted.length,
                    itemBuilder: (context, index) {
                      final item = sorted[index];
                      final isSelected = _selectedItemIds.contains(item.itemId);
                      final alreadyInList = pendingNames.contains(item.name.toLowerCase());

                      return _InventoryPickerRow(
                        item: item,
                        s: s,
                        isSelected: isSelected,
                        alreadyInList: alreadyInList,
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedItemIds.remove(item.itemId);
                            } else {
                              _selectedItemIds.add(item.itemId);
                            }
                          });
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: _selectedItemIds.isEmpty
                      ? null
                      : () {
                          final itemList = allItems.valueOrNull ?? <Item>[];
                          final selectedItems = itemList
                              .where((i) => _selectedItemIds.contains(i.itemId))
                              .toList();
                          final newItems = selectedItems
                              .map((item) => ShoppingListItem(
                                    listId: const Uuid().v4(),
                                    familyId: widget.currentFamilyId,
                                    itemName: item.name,
                                    quantity: 1,
                                    addedBy: widget.currentUserId,
                                    createdAt: DateTime.now(),
                                  ))
                              .toList();
                          ref.read(shoppingListProvider.notifier).addItems(newItems);
                          Navigator.of(context).pop();
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: _selectedItemIds.isEmpty
                          ? AppColors.outlineVariant
                          : AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        _selectedItemIds.isEmpty
                            ? s.shoppingConfirmAdd
                            : '${s.shoppingConfirmAdd} (${_selectedItemIds.length})',
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _selectedItemIds.isEmpty
                              ? AppColors.onSurfaceVariant
                              : AppColors.onPrimary,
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

class _InventoryPickerRow extends StatelessWidget {
  final Item item;
  final S s;
  final bool isSelected;
  final bool alreadyInList;
  final VoidCallback onTap;

  const _InventoryPickerRow({
    required this.item,
    required this.s,
    required this.isSelected,
    required this.alreadyInList,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget row = GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.secondary : AppColors.outlineVariant,
                  width: 2,
                ),
                color: isSelected ? AppColors.secondary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: AppColors.onPrimary)
                  : null,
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
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (alreadyInList)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.outlineVariant,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            s.shoppingAlreadyAdded,
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback: AppTextStyles.bodyFontFallback,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${s.category(item.category)} · ${item.quantity} ${s.unit(item.unit)}',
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
            const SizedBox(width: 8),
            if (item.isExpired)
              _ExpiryBadge(label: s.cardExpired, color: AppColors.tertiary)
            else if (item.isExpiringSoon)
              _ExpiryBadge(label: s.cardExpiresSoon, color: AppColors.error, textColor: Colors.white)
            else if (item.isLowStock)
              _ExpiryBadge(label: s.cardLowStock, color: AppColors.tertiary),
          ],
        ),
      ),
    );

    if (alreadyInList && !isSelected) {
      row = Opacity(opacity: 0.45, child: row);
    }

    return row;
  }
}

class _ExpiryBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? textColor;

  const _ExpiryBadge({required this.label, required this.color, this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppTextStyles.bodyFont,
          fontFamilyFallback: AppTextStyles.bodyFontFallback,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: textColor,
        ),
      ),
    );
  }
}

class _ShoppingCheckItem extends ConsumerStatefulWidget {
  final ShoppingListItem item;
  final String addedByName;
  final bool isCompleted;
  final S s;

  const _ShoppingCheckItem({
    required this.item,
    required this.addedByName,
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () async {
              setState(() {
                _checked = !_checked;
              });
              await ref
                  .read(shoppingListProvider.notifier)
                  .togglePurchased(widget.item.listId);
            },
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              color: Colors.transparent,
              child: Container(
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
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () {
                final allItems = ref.read(allItemsProvider).valueOrNull ?? <Item>[];
                final matched = allItems.where(
                  (i) => i.name.toLowerCase() == widget.item.itemName.toLowerCase(),
                );
                if (matched.isNotEmpty) {
                  context.go(AppRoutes.itemDetail.replaceAll(':itemId', matched.first.itemId));
                }
              },
              onLongPress: () => _showDeleteConfirm(context),
              behavior: HitTestBehavior.opaque,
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
            onPressed: () async {
              await ref
                  .read(shoppingListProvider.notifier)
                  .removeItem(widget.item.listId);
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
              }
            },
            child: Text(widget.s.shoppingDelete),
          ),
        ],
      ),
    );
  }
}
