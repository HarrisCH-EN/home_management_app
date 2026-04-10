import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/services/glm_vision_service.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:uuid/uuid.dart';

class BatchReviewScreen extends ConsumerStatefulWidget {
  final String imagePath;
  final ScanMode scanMode;

  const BatchReviewScreen({
    super.key,
    required this.imagePath,
    this.scanMode = ScanMode.object,
  });

  @override
  ConsumerState<BatchReviewScreen> createState() => _BatchReviewScreenState();
}

class _BatchReviewScreenState extends ConsumerState<BatchReviewScreen> {
  List<_EditableItem> _items = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _recognize();
  }

  Future<void> _recognize() async {
    final results = await GlmVisionService.recognizeMultiple(
      widget.imagePath,
      mode: widget.scanMode,
    );
    if (!mounted) return;
    setState(() {
      _items = results.map((r) => _EditableItem.fromRecognized(r)).toList();
      _isLoading = false;
    });
  }

  Future<void> _saveAll() async {
    setState(() => _isSaving = true);
    final now = DateTime.now();
    final notifier = ref.read(itemsNotifierProvider.notifier);

    for (final item in _items) {
      final model = Item(
        itemId: const Uuid().v4(),
        familyId: 'family_vance',
        name: item.name,
        brand: item.brand,
        category: item.category,
        quantity: item.quantity,
        maxQuantity: item.quantity,
        unit: item.unit,
        location: item.location,
        lowStockThreshold: 1,
        status: 'unopened',
        addedBy: 'user_eleanor',
        price: item.price,
        createdAt: now,
        updatedAt: now,
      );
      await notifier.addItem(model);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已存入 ${_items.length} 件物品'),
        backgroundColor: AppColors.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    context.go(AppRoutes.inventory);
  }

  void _editItem(int index) {
    final item = _items[index];
    final nameCtrl = TextEditingController(text: item.name);
    final brandCtrl = TextEditingController(text: item.brand);
    const validUnits = [
      'units',
      'jars',
      'bottles',
      'packs',
      'kg',
      'liters',
      'tablets',
      'bags',
      'boxes',
      'cans',
    ];
    const validLocations = [
      'Kitchen',
      'Pantry',
      'Refrigerator',
      'Freezer',
      'Bathroom',
      'Medicine Cabinet',
      'Storage Room',
      'Garage',
      'Bedroom',
      'Living Room',
    ];

    SubCategory? selectedSubCategory = CategoryGroup.findByKey(item.category);
    CategoryGroup selectedGroup = selectedSubCategory != null
        ? (categoryGroups.firstWhere(
            (g) => g.children.contains(selectedSubCategory),
            orElse: () => categoryGroups.first,
          ))
        : categoryGroups.first;

    if (!selectedGroup.children.contains(selectedSubCategory)) {
      selectedSubCategory = selectedGroup.children.first;
    }

    int quantity = item.quantity;
    String unit = validUnits.contains(item.unit) ? item.unit : 'units';
    String location = validLocations.contains(item.location)
        ? item.location
        : 'Kitchen';
    final priceCtrl = TextEditingController(
      text: item.price?.toStringAsFixed(2) ?? '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '编辑物品',
                style: TextStyle(
                  fontFamily: AppTextStyles.headlineFont,
                  fontFamilyFallback: AppTextStyles.headlineFontFallback,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  fontStyle: FontStyle.italic,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: '名称',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: brandCtrl,
                decoration: InputDecoration(
                  labelText: '品牌',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<CategoryGroup>(
                      value: selectedGroup,
                      decoration: InputDecoration(
                        labelText: '分类组',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: categoryGroups
                          .map(
                            (g) => DropdownMenuItem(
                              value: g,
                              child: Text(g.labelZh),
                            ),
                          )
                          .toList(),
                      onChanged: (g) {
                        if (g != null) {
                          setSheetState(() {
                            selectedGroup = g;
                            selectedSubCategory = g.children.first;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<SubCategory>(
                      value: selectedSubCategory,
                      decoration: InputDecoration(
                        labelText: '子分类',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: selectedGroup.children
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.labelZh),
                            ),
                          )
                          .toList(),
                      onChanged: (c) {
                        if (c != null) {
                          setSheetState(() => selectedSubCategory = c);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: quantity,
                      decoration: InputDecoration(
                        labelText: '数量',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: List.generate(20, (i) => i + 1)
                          .map(
                            (n) =>
                                DropdownMenuItem(value: n, child: Text('$n')),
                          )
                          .toList(),
                      onChanged: (v) => quantity = v ?? quantity,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: unit,
                      decoration: InputDecoration(
                        labelText: '单位',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: validUnits
                          .map(
                            (u) => DropdownMenuItem(value: u, child: Text(u)),
                          )
                          .toList(),
                      onChanged: (v) => unit = v ?? unit,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '单价 (¥)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: location,
                decoration: InputDecoration(
                  labelText: '存放位置',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: validLocations
                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                    .toList(),
                onChanged: (v) => location = v ?? location,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _items[index] = _EditableItem(
                        name: nameCtrl.text.trim().isEmpty
                            ? item.name
                            : nameCtrl.text.trim(),
                        brand: brandCtrl.text.trim(),
                        category: selectedSubCategory!.key,
                        quantity: quantity,
                        unit: unit,
                        location: location,
                        price: double.tryParse(priceCtrl.text.trim()),
                      );
                    });
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    '保存',
                    style: TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontFamilyFallback: AppTextStyles.bodyFontFallback,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.primary,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _isLoading ? 'AI 识别中...' : '识别结果 (${_items.length}件物品)',
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_items.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: AppColors.onSurfaceVariant.withValues(
                          alpha: 0.3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '未识别到物品',
                        style: TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
                          fontFamilyFallback:
                              AppTextStyles.headlineFontFallback,
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: AppColors.onSurfaceVariant.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.outlineVariant.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.primaryFixed,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.inventory_2_outlined,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.headlineFont,
                                      fontFamilyFallback:
                                          AppTextStyles.headlineFontFallback,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${s.category(item.category)}  ·  ${item.quantity} ${item.unit}${item.price != null ? '  ·  ¥${item.price!.toStringAsFixed(2)}' : ''}',
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.bodyFont,
                                      fontFamilyFallback:
                                          AppTextStyles.bodyFontFallback,
                                      fontSize: 12,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _editItem(index),
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            if (!_isLoading && _items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: GestureDetector(
                  onTap: _isSaving ? null : _saveAll,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: _isSaving
                          ? AppColors.secondaryFixed.withValues(alpha: 0.5)
                          : AppColors.secondaryFixed,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadow.withValues(alpha: 0.15),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child: _isSaving
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.onSecondaryFixedVariant,
                              ),
                            )
                          : Text(
                              '全部存入档案',
                              style: TextStyle(
                                fontFamily: AppTextStyles.headlineFont,
                                fontFamilyFallback:
                                    AppTextStyles.headlineFontFallback,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                fontStyle: FontStyle.italic,
                                color: AppColors.onSecondaryFixedVariant,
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

class _EditableItem {
  final String name;
  final String brand;
  final String category;
  final int quantity;
  final String unit;
  final String location;
  final double? price;

  _EditableItem({
    required this.name,
    required this.brand,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.location,
    this.price,
  });

  factory _EditableItem.fromRecognized(RecognizedItem r) {
    return _EditableItem(
      name: r.name ?? '未知物品',
      brand: r.brand ?? '',
      category:
          r.category ??
          (categoryGroups.isNotEmpty && categoryGroups.first.children.isNotEmpty
              ? categoryGroups.first.children.first.key
              : 'Food_Staple'),
      quantity: r.quantity ?? 1,
      unit: r.unit ?? 'units',
      location: 'Kitchen',
      price: r.price,
    );
  }
}
