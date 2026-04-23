import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/motion.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/models/item_transaction.dart';
import 'package:home_management_app/data/models/shopping_list_item.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';

class ShoppingScreen extends ConsumerStatefulWidget {
  const ShoppingScreen({super.key});

  @override
  ConsumerState<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends ConsumerState<ShoppingScreen> {
  bool _isFabExpanded = false;

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));
    final items = ref.watch(shoppingListProvider);
    final memberNames = ref.watch(memberNameByIdProvider);
    final currentFamilyId = ref.watch(currentFamilyIdProvider);
    final currentUserId = ref.watch(currentUserIdProvider);
    final inventoryItems = ref.watch(allItemsProvider).valueOrNull ?? <Item>[];
    final inventoryByName = {
      for (final item in inventoryItems) item.name.toLowerCase(): item,
    };
    final pendingItems = items.where((i) => !i.purchased).toList();
    final purchasedItems = items.where((i) => i.purchased).toList();
    final pendingGroups = _groupShoppingItems(pendingItems, inventoryByName);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.shoppingTitle,
                        style: TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
                          fontFamilyFallback: AppTextStyles.headlineFontFallback,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.italic,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: items.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                          child: _ShoppingEmptyState(s: s),
                        )
                      : _ShoppingPagedSections(
                          s: s,
                          pendingItems: pendingItems,
                          purchasedItems: purchasedItems,
                          pendingGroups: pendingGroups,
                          memberNames: memberNames,
                          inventoryByName: inventoryByName,
                        ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_isFabExpanded,
              child: AnimatedOpacity(
                opacity: _isFabExpanded ? 1 : 0,
                duration: AppDurations.quick,
                curve: AppCurves.standard,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _isFabExpanded = false),
                  child: Container(color: Colors.white.withValues(alpha: 0.28)),
                ),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: _ShoppingFabMenu(
                s: s,
                currentFamilyId: currentFamilyId,
                currentUserId: currentUserId,
                expanded: _isFabExpanded,
                onExpandedChanged: (expanded) {
                  if (_isFabExpanded == expanded) return;
                  setState(() => _isFabExpanded = expanded);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShoppingFabMenu extends ConsumerStatefulWidget {
  final S s;
  final String currentFamilyId;
  final String currentUserId;
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;

  const _ShoppingFabMenu({
    required this.s,
    required this.currentFamilyId,
    required this.currentUserId,
    required this.expanded,
    required this.onExpandedChanged,
  });

  @override
  ConsumerState<_ShoppingFabMenu> createState() => _ShoppingFabMenuState();
}

class _ShoppingFabMenuState extends ConsumerState<_ShoppingFabMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _menuAnimation;
  late final Animation<double> _fabShiftAnimation;
  late final Animation<double> _fabFadeAnimation;
  late final Animation<double> _fabScaleAnimation;

  bool get _expanded => widget.expanded;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.emphasized,
      reverseDuration: AppDurations.quick,
    );
    _menuAnimation = CurvedAnimation(
      parent: _controller,
      curve: AppCurves.emphasized,
      reverseCurve: AppCurves.accelerate,
    );
    _fabShiftAnimation = Tween<double>(begin: 0, end: -32).animate(
      CurvedAnimation(parent: _controller, curve: AppCurves.decelerate),
    );
    _fabFadeAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: AppCurves.standard),
    );
    _fabScaleAnimation = Tween<double>(begin: 1, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: AppCurves.emphasized),
    );
  }

  @override
  void didUpdateWidget(covariant _ShoppingFabMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded == widget.expanded) return;
    if (widget.expanded) {
      _controller.forward(from: 0);
    } else {
      _controller.reverse();
    }
  }

  Future<void> _toggleMenu() async {
    widget.onExpandedChanged(!_expanded);
  }

  Future<void> _openManualAdd() async {
    await _toggleMenu();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _InventoryPickerSheet(
        s: widget.s,
        currentFamilyId: widget.currentFamilyId,
        currentUserId: widget.currentUserId,
      ),
    );
  }

  Future<void> _runAutoAdd() async {
    final allItemList = ref.read(allItemsProvider).valueOrNull ?? <Item>[];
    final existingNames = ref
        .read(shoppingListProvider)
        .map((i) => i.itemName.toLowerCase())
        .toSet();
    final lowStockToAdd = allItemList
        .where(
          (i) => i.isLowStock && !existingNames.contains(i.name.toLowerCase()),
        )
        .toList();

    await _toggleMenu();
    if (!mounted) return;

    if (lowStockToAdd.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.s.shoppingAutoAddNone),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final newItems = lowStockToAdd
        .map(
          (item) => ShoppingListItem(
            listId: const Uuid().v4(),
            familyId: widget.currentFamilyId,
            itemName: item.name,
            quantity: 1,
            addedBy: widget.currentUserId,
            createdAt: DateTime.now(),
          ),
        )
        .toList();

    ref.read(shoppingListProvider.notifier).addItems(newItems);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.s.shoppingAutoAddResult(newItems.length)),
        backgroundColor: AppColors.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      height: 76,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_expanded,
              child: AnimatedBuilder(
                animation: _menuAnimation,
                builder: (context, child) {
                  final visibleProgress = _menuAnimation.value.clamp(0.0, 1.0);
                  return ClipRect(
                    child: Align(
                      alignment: Alignment.centerRight,
                      widthFactor: visibleProgress,
                      child: Transform.translate(
                        offset: Offset((1 - visibleProgress) * 72, 0),
                        child: Opacity(
                          opacity: visibleProgress,
                          child: child,
                        ),
                      ),
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _ShoppingFabActionButton(
                      icon: Icons.auto_awesome_rounded,
                      label: '自动导入',
                      onTap: _runAutoAdd,
                    ),
                    const SizedBox(width: 12),
                    _ShoppingFabActionButton(
                      icon: Icons.edit_note_rounded,
                      label: widget.s.shoppingAddManual,
                      onTap: _openManualAdd,
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(_fabShiftAnimation.value, 0),
                child: FadeTransition(
                  opacity: _fabFadeAnimation,
                  child: ScaleTransition(
                    scale: _fabScaleAnimation,
                    child: child,
                  ),
                ),
              );
            },
            child: SizedBox(
              width: 60,
              height: 60,
              child: FloatingActionButton(
                onPressed: _toggleMenu,
                backgroundColor: AppColors.secondary,
                elevation: 0,
                shape: const CircleBorder(),
                child: AnimatedRotation(
                  turns: _expanded ? 0.125 : 0,
                  duration: AppDurations.standard,
                  curve: AppCurves.emphasized,
                  child: const Icon(
                    Icons.add,
                    size: 30,
                    color: AppColors.onSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Map<String, List<ShoppingListItem>> _groupShoppingItems(
  List<ShoppingListItem> items,
  Map<String, Item> inventoryByName,
) {
  final groups = <String, List<ShoppingListItem>>{};
  for (final item in items) {
    final inventoryItem = inventoryByName[item.itemName.toLowerCase()];
    final category = inventoryItem?.category;
    final key = (category == null || category.isEmpty) ? '__uncategorized__' : category;
    groups.putIfAbsent(key, () => []).add(item);
  }

  final sortedKeys = groups.keys.toList()
    ..sort((a, b) {
      if (a == '__uncategorized__') return 1;
      if (b == '__uncategorized__') return -1;
      return a.toLowerCase().compareTo(b.toLowerCase());
    });

  return {
    for (final key in sortedKeys)
      key: (groups[key]!..sort(
            (a, b) => a.createdAt.compareTo(b.createdAt),
          )),
  };
}

String _categoryLabel(S s, String? rawCategory) {
  if (rawCategory == null || rawCategory.isEmpty || rawCategory == '__uncategorized__') {
    return s.shoppingUncategorized;
  }
  return s.category(rawCategory);
}

class _ShoppingPagedSections extends StatefulWidget {
  final S s;
  final List<ShoppingListItem> pendingItems;
  final List<ShoppingListItem> purchasedItems;
  final Map<String, List<ShoppingListItem>> pendingGroups;
  final Map<String, String> memberNames;
  final Map<String, Item> inventoryByName;

  const _ShoppingPagedSections({
    required this.s,
    required this.pendingItems,
    required this.purchasedItems,
    required this.pendingGroups,
    required this.memberNames,
    required this.inventoryByName,
  });

  @override
  State<_ShoppingPagedSections> createState() => _ShoppingPagedSectionsState();
}

class _ShoppingPagedSectionsState extends State<_ShoppingPagedSections> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pendingEntries = <Widget>[];
    for (final entry in widget.pendingGroups.entries) {
      pendingEntries.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: _ShoppingCategoryHeader(
            title: _categoryLabel(widget.s, entry.key),
            count: entry.value.length,
          ),
        ),
      );
      pendingEntries.add(const SizedBox(height: 8));
      for (final item in entry.value) {
        pendingEntries.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: _ShoppingCheckItem(
              key: ValueKey(item.listId),
              item: item,
              addedByName: widget.memberNames[item.addedBy] ?? item.addedBy,
              categoryName: _categoryLabel(
                widget.s,
                widget.inventoryByName[item.itemName.toLowerCase()]?.category,
              ),
              price: widget.inventoryByName[item.itemName.toLowerCase()]?.price,
              s: widget.s,
              compact: true,
            ),
          ),
        );
      }
    }

        return Stack(
      children: [
        Positioned.fill(
          child: KeyedSubtree(
            key: ValueKey(
              '${widget.pendingItems.length}-${widget.purchasedItems.length}',
            ),
            child: PageView(
              controller: _pageController,
              allowImplicitScrolling: false,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              children: [
                _ShoppingPageSurface(
                  title: widget.s.shoppingPendingGroupTitle,
                  count: widget.pendingItems.length,
                  icon: Icons.pending_actions_rounded,
                  child: widget.pendingItems.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.fromLTRB(20, 12, 20, 140),
                          child: _ShoppingSectionEmptyFullscreen(),
                        )
                      : ListView(
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.only(top: 8, bottom: 140),
                          children: pendingEntries,
                        ),
                ),
                _ShoppingPageSurface(
                  title: widget.s.shoppingCompletedGroupTitle,
                  count: widget.purchasedItems.length,
                  icon: Icons.inventory_2_outlined,
                  child: widget.purchasedItems.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.fromLTRB(20, 12, 20, 140),
                          child: _ShoppingSectionEmptyFullscreen(),
                        )
                      : ListView.builder(
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 140),
                          itemCount: widget.purchasedItems.length,
                          itemBuilder: (context, index) {
                            final item = widget.purchasedItems[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Opacity(
                                opacity: 0.62,
                                child: _ShoppingCheckItem(
                                  key: ValueKey(item.listId),
                                  item: item,
                                  addedByName:
                                      widget.memberNames[item.addedBy] ?? item.addedBy,
                                  categoryName: _categoryLabel(
                                    widget.s,
                                    widget.inventoryByName[item.itemName.toLowerCase()]
                                        ?.category,
                                  ),
                                  price:
                                      widget.inventoryByName[item.itemName.toLowerCase()]
                                          ?.price,
                                  isCompleted: true,
                                  s: widget.s,
                                  compact: true,
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 18,
          child: IgnorePointer(
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow.withValues(alpha: 0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ShoppingPageDot(isActive: _currentPage == 0),
                      const SizedBox(width: 8),
                      _ShoppingPageDot(isActive: _currentPage == 1),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ShoppingFabActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShoppingFabActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_ShoppingFabActionButton> createState() => _ShoppingFabActionButtonState();
}

class _ShoppingFabActionButtonState extends State<_ShoppingFabActionButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() {
      _pressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: AppDurations.quick,
        curve: AppCurves.emphasized,
        child: AnimatedContainer(
          duration: AppDurations.standard,
          curve: AppCurves.standard,
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: _pressed ? 0.92 : 1),
            borderRadius: AppRadii.extraLargeBorder,
            boxShadow: AppShadows.floating,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: AppColors.onPrimary, size: 22),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShoppingPageDot extends StatelessWidget {
  final bool isActive;

  const _ShoppingPageDot({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppDurations.standard,
      curve: AppCurves.emphasized,
      width: isActive ? 18 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.primary
            : AppColors.outlineVariant.withValues(alpha: 0.8),
        borderRadius: AppRadii.pillBorder,
      ),
    );
  }
}

class _ShoppingPageSurface extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Widget child;

  const _ShoppingPageSurface({
    required this.title,
    required this.count,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: AppRadii.smallBorder,
                ),
                child: Icon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTextStyles.headlineFont,
                    fontFamilyFallback: AppTextStyles.headlineFontFallback,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    color: AppColors.primary,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: AppDurations.standard,
                curve: AppCurves.standard,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: AppRadii.pillBorder,
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _ShoppingSectionEmptyFullscreen extends StatelessWidget {
  const _ShoppingSectionEmptyFullscreen();

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppDurations.standard,
      curve: AppCurves.standard,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: AppRadii.extraLargeBorder,
        boxShadow: AppShadows.soft,
      ),
      child: const Center(
        child: Icon(
          Icons.shopping_cart_outlined,
          size: 42,
          color: AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ShoppingCategoryHeader extends StatelessWidget {
  final String title;
  final int count;

  const _ShoppingCategoryHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _ShoppingEmptyState extends StatelessWidget {
  final S s;

  const _ShoppingEmptyState({required this.s});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppDurations.emphasized,
      curve: AppCurves.decelerate,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: AppRadii.extraLargeBorder,
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          AnimatedContainer(
            duration: AppDurations.standard,
            curve: AppCurves.emphasized,
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadii.extraLargeBorder,
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 36,
              color: AppColors.secondary.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            s.shoppingEmptyTitle,
            style: TextStyle(
              fontFamily: AppTextStyles.headlineFont,
              fontFamilyFallback: AppTextStyles.headlineFontFallback,
              fontSize: 20,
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
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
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
  ConsumerState<_InventoryPickerSheet> createState() =>
      _InventoryPickerSheetState();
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
      sorted =
          sorted.where((i) => i.name.toLowerCase().contains(query)).toList();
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
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadii.topSheetBorder,
          boxShadow: AppShadows.floating,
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
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.onSurfaceVariant,
                    ),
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
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.smallBorder,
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
                            color: AppColors.onSurfaceVariant.withValues(
                              alpha: 0.3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _searchQuery.isNotEmpty
                                ? s.searchEmpty
                                : s.shoppingInventoryEmpty,
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback:
                                  AppTextStyles.bodyFontFallback,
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
                      final alreadyInList =
                          pendingNames.contains(item.name.toLowerCase());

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
                              .map(
                                (item) => ShoppingListItem(
                                  listId: const Uuid().v4(),
                                  familyId: widget.currentFamilyId,
                                  itemName: item.name,
                                  quantity: 1,
                                  addedBy: widget.currentUserId,
                                  createdAt: DateTime.now(),
                                ),
                              )
                              .toList();
                          ref.read(shoppingListProvider.notifier).addItems(newItems);
                          Navigator.of(context).pop();
                        },
                  child: AnimatedContainer(
                    duration: AppDurations.standard,
                    curve: AppCurves.standard,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: _selectedItemIds.isEmpty
                          ? AppColors.outlineVariant
                          : AppColors.primary,
                      borderRadius: AppRadii.smallBorder,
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
                  color: isSelected
                      ? AppColors.secondary
                      : AppColors.outlineVariant,
                  width: 2,
                ),
                color: isSelected ? AppColors.secondary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: AppColors.onPrimary,
                    )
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
                            fontFamilyFallback:
                                AppTextStyles.headlineFontFallback,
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.outlineVariant,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            s.shoppingAlreadyAdded,
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback:
                                  AppTextStyles.bodyFontFallback,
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
              _ExpiryBadge(
                label: s.cardExpiresSoon,
                color: AppColors.error,
                textColor: Colors.white,
              )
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
  final String categoryName;
  final double? price;
  final bool isCompleted;
  final S s;
  final bool compact;

  const _ShoppingCheckItem({
    super.key,
    required this.item,
    required this.addedByName,
    required this.categoryName,
    required this.price,
    this.isCompleted = false,
    required this.s,
    this.compact = false,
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
  void didUpdateWidget(covariant _ShoppingCheckItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.listId != widget.item.listId ||
        oldWidget.isCompleted != widget.isCompleted) {
      _checked = widget.isCompleted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final priceLabel = widget.price == null
        ? null
        : '¥${widget.price!.toStringAsFixed(widget.price! % 1 == 0 ? 0 : 2)}';
    final showStatusBadge = !widget.compact;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 14 : 16,
        vertical: widget.compact ? 12 : 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(widget.compact ? 16 : 18),
        border: Border.all(
          color: _checked
              ? AppColors.secondary.withValues(alpha: 0.16)
              : AppColors.outlineVariant.withValues(alpha: 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
              width: widget.compact ? 30 : 36,
              height: widget.compact ? 30 : 36,
              alignment: Alignment.center,
              color: Colors.transparent,
              child: Container(
                width: widget.compact ? 22 : 26,
                height: widget.compact ? 22 : 26,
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
                  context.push(
                    AppRoutes.itemDetail.replaceAll(':itemId', matched.first.itemId),
                  );
                }
              },
              onLongPress: () => _showDeleteConfirm(context),
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.item.itemName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTextStyles.headlineFont,
                            fontFamilyFallback:
                                AppTextStyles.headlineFontFallback,
                            fontSize: widget.compact ? 16 : 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                            decoration:
                                _checked ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                      if (showStatusBadge) ...[
                        const SizedBox(width: 8),
                        _ShoppingStatusBadge(
                          label: widget.isCompleted
                              ? widget.s.shoppingCompletedGroupTitle
                              : widget.s.shoppingPendingGroupTitle,
                          color: widget.isCompleted
                              ? AppColors.secondary
                              : AppColors.primary,
                          background: widget.isCompleted
                              ? AppColors.secondaryContainer
                              : AppColors.primary.withValues(alpha: 0.1),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (widget.compact)
                    Text(
                      '${widget.s.shoppingQty}: ${widget.item.quantity} · ${widget.addedByName} · ${widget.categoryName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: AppTextStyles.bodyFontFallback,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurfaceVariant,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _ShoppingMetaChip(
                          icon: Icons.sell_outlined,
                          label: widget.categoryName,
                        ),
                        _ShoppingMetaChip(
                          icon: Icons.layers_outlined,
                          label: '${widget.s.shoppingQty}: ${widget.item.quantity}',
                        ),
                        _ShoppingMetaChip(
                          icon: Icons.person_outline_rounded,
                          label: widget.addedByName,
                        ),
                        if (priceLabel != null)
                          _ShoppingMetaChip(
                            icon: Icons.payments_outlined,
                            label: priceLabel,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isCompleted) ...[
                IconButton(
                  onPressed: () => _receiveToInventory(context),
                  icon: const Icon(
                    Icons.inventory_2_outlined,
                    size: 18,
                    color: AppColors.secondary,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: widget.s.shoppingReceiveToInventory,
                ),
                const SizedBox(width: 10),
              ],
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
        ],
      ),
    );
  }

  void _receiveToInventory(BuildContext context) {
    final allItems = ref.read(allItemsProvider).valueOrNull ?? <Item>[];
    final matched = allItems.where(
      (i) => i.name.toLowerCase() == widget.item.itemName.toLowerCase(),
    );

    if (matched.isNotEmpty) {
      final existing = matched.first;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(widget.s.shoppingReceiveConfirm),
          content: Text(
            widget.s.shoppingReceivedSuccess(
              widget.item.itemName,
              widget.item.quantity,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(widget.s.inventoryCancel),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                final restockItem = existing.copyWith(
                  quantity: widget.item.quantity,
                );
                await ref.read(itemsNotifierProvider.notifier).addItem(
                      restockItem,
                      source: TransactionSource.shoppingReceived,
                    );
                await ref
                    .read(shoppingListProvider.notifier)
                    .removeItem(widget.item.listId);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      widget.s.shoppingReceivedSuccess(
                        widget.item.itemName,
                        widget.item.quantity,
                      ),
                    ),
                    backgroundColor: AppColors.secondary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
              child: Text(widget.s.commonConfirm),
            ),
          ],
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.s.shoppingAddToInventoryPrompt,
                style: TextStyle(
                  fontFamily: AppTextStyles.bodyFont,
                  fontFamilyFallback: AppTextStyles.bodyFontFallback,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.push(
                      '${AppRoutes.addItem}?name=${Uri.encodeComponent(widget.item.itemName)}&qty=${widget.item.quantity}',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(widget.s.shoppingAddToInventory),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(widget.s.shoppingMarkPurchasedOnly),
                ),
              ),
            ],
          ),
        ),
      );
    }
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

class _ShoppingStatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color background;

  const _ShoppingStatusBadge({
    required this.label,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppTextStyles.bodyFont,
          fontFamilyFallback: AppTextStyles.bodyFontFallback,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _ShoppingMetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ShoppingMetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
