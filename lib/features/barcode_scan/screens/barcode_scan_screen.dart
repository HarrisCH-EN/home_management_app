import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';

class BarcodeScanScreen extends ConsumerStatefulWidget {
  const BarcodeScanScreen({super.key});

  @override
  ConsumerState<BarcodeScanScreen> createState() => _BarcodeScanScreenState();
}

class _BarcodeScanScreenState extends ConsumerState<BarcodeScanScreen> {
  final _uuid = const Uuid();
  MobileScannerController? _controller;
  String? _scannedBarcode;
  bool _isScanning = true;

  CategoryGroup _selectedGroup = categoryGroups.first;
  late SubCategory _selectedSubCategory;
  String _selectedLocation = 'Kitchen';
  int _quantity = 1;
  String _itemName = '';
  String _brand = '';
  DateTime? _estimatedExpiration;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
    _selectedSubCategory = _selectedGroup.children.first;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_isScanning) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    setState(() {
      _scannedBarcode = barcode.rawValue;
      _isScanning = false;
      _controller?.stop();
    });

    _simulateProductLookup(barcode.rawValue!);
  }

  void _simulateProductLookup(String barcode) {
    final mockProducts = {
      '6901234567890': {
        'name': 'Organic Green Tea',
        'brand': 'Lipton',
        'category': 'Drink_TeaCoffee',
      },
      '4006381333634': {
        'name': 'Whole Milk',
        'brand': 'Weihenstephan',
        'category': 'Food_MeatDairy',
      },
      '7622210449235': {
        'name': 'Dark Chocolate 70%',
        'brand': 'Lindt',
        'category': 'Food_Snack',
      },
      '5000159407232': {
        'name': 'Olive Oil Extra Virgin',
        'brand': 'Filippo Berio',
        'category': 'Food_Seasoning',
      },
      '4902430735656': {
        'name': 'Soy Sauce',
        'brand': 'Kikkoman',
        'category': 'Food_Seasoning',
      },
    };

    final product = mockProducts[barcode];
    if (product != null) {
      final catKey = product['category'] as String;
      final subCat = CategoryGroup.findByKey(catKey);
      setState(() {
        _itemName = product['name'] as String;
        _brand = product['brand'] as String;
        if (subCat != null) {
          _selectedSubCategory = subCat;
          _selectedGroup = categoryGroups.firstWhere(
            (g) => g.children.contains(subCat),
            orElse: () => categoryGroups.first,
          );
        }
      });
    } else {
      setState(() {
        _itemName = 'Unknown Product ($barcode)';
        _brand = 'Unknown';
      });
    }
  }

  void _rescan() {
    setState(() {
      _scannedBarcode = null;
      _isScanning = true;
      _itemName = '';
      _brand = '';
    });
    _controller?.start();
  }

  Future<void> _confirmAndArchive() async {
    final s = S(ref.watch(l10nProvider));
    if (_itemName.isEmpty) return;

    final newItem = Item(
      itemId: _uuid.v4(),
      familyId: 'family_vance',
      name: _itemName,
      brand: _brand,
      category: _selectedSubCategory.key,
      quantity: _quantity,
      maxQuantity: _quantity * 2,
      unit: 'units',
      location: _selectedLocation,
      expireDate: _estimatedExpiration,
      lowStockThreshold: 1,
      status: 'unopened',
      addedBy: 'user_eleanor',
      imageUrl: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await ref.read(itemsNotifierProvider.notifier).addItem(newItem);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.addItemAdded(_itemName)),
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      context.go(AppRoutes.inventory);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => context.go(AppRoutes.home),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      s.barcodeTitle,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert,
                        color: AppColors.primary,
                      ),
                      onSelected: (value) {
                        if (value == 'torch') {
                          _controller?.toggleTorch();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'torch',
                          child: Row(
                            children: [
                              const Icon(Icons.flash_on, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                s.isZh ? '开关闪光灯' : 'Toggle Flash',
                                style: TextStyle(
                                  fontFamily: AppTextStyles.bodyFont,
                                  fontFamilyFallback:
                                      AppTextStyles.bodyFontFallback,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_isScanning)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 1,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: MobileScanner(
                            controller: _controller,
                            onDetect: _onDetect,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.barcodeScanning,
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 14,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryFixed,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.onSecondaryFixedVariant,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.barcodeProductFound,
                                style: TextStyle(
                                  fontFamily: AppTextStyles.headlineFont,
                                  fontFamilyFallback:
                                      AppTextStyles.headlineFontFallback,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSecondaryFixedVariant,
                                ),
                              ),
                              Text(
                                'Barcode: $_scannedBarcode',
                                style: TextStyle(
                                  fontFamily: AppTextStyles.bodyFont,
                                  fontFamilyFallback:
                                      AppTextStyles.bodyFontFallback,
                                  fontSize: 12,
                                  color: AppColors.onSecondaryFixedVariant,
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
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _itemName,
                        style: TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
                          fontFamilyFallback:
                              AppTextStyles.headlineFontFallback,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _brand,
                        style: TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
                          fontFamilyFallback:
                              AppTextStyles.headlineFontFallback,
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: AppColors.primaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryFixed,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          s.category(_selectedSubCategory.key),
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
                            fontFamilyFallback: AppTextStyles.bodyFontFallback,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: AppColors.onSecondaryFixedVariant,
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
                  child: Text(
                    s.inventoryEdit,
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
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: _TwoLevelCategoryField(
                    label: s.addItemCategory,
                    selectedGroup: _selectedGroup,
                    selectedSubCategory: _selectedSubCategory,
                    onGroupChanged: (g) {
                      setState(() {
                        _selectedGroup = g;
                        _selectedSubCategory = g.children.first;
                      });
                    },
                    onSubCategoryChanged: (c) {
                      setState(() => _selectedSubCategory = c);
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: _DropdownField(
                    label: s.addItemLocation,
                    value: _selectedLocation,
                    items: AppConstants.defaultLocations,
                    displayName: (item) => s.location(item),
                    onChanged: (v) => setState(() => _selectedLocation = v!),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: _QuantityStepper(
                    label: s.addItemQuantity,
                    quantity: _quantity,
                    onChanged: (v) => setState(() => _quantity = v),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: _DatePickerField(
                    label: s.addItemExpiresBy,
                    value: _estimatedExpiration,
                    placeholder: s.addItemSelectDate,
                    onSelected: (d) => setState(() => _estimatedExpiration = d),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _confirmAndArchive,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            s.barcodeConfirmArchive,
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback:
                                  AppTextStyles.bodyFontFallback,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _rescan,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              s.barcodeRescan,
                              style: TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
                                fontFamilyFallback:
                                    AppTextStyles.bodyFontFallback,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final String Function(String)? displayName;
  final ValueChanged<String?> onChanged;
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    this.displayName,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: items
                  .map(
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(
                        displayName != null ? displayName!(i) : i,
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final String label;
  final int quantity;
  final ValueChanged<int> onChanged;
  const _QuantityStepper({
    required this.label,
    required this.quantity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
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
        const Spacer(),
        IconButton(
          onPressed: quantity > 1 ? () => onChanged(quantity - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        Container(
          width: 48,
          alignment: Alignment.center,
          child: Text(
            '$quantity',
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton(
          onPressed: () => onChanged(quantity + 1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final String? placeholder;
  final ValueChanged<DateTime> onSelected;
  const _DatePickerField({
    required this.label,
    required this.value,
    this.placeholder,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.now().add(const Duration(days: 30)),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 3650)),
        );
        if (date != null) onSelected(date);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value != null
                      ? '${value!.year}-${value!.month.toString().padLeft(2, '0')}-${value!.day.toString().padLeft(2, '0')}'
                      : (placeholder ?? 'Select date'),
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    fontSize: 14,
                    color: value != null
                        ? AppColors.onSurface
                        : AppColors.onSurfaceVariant,
                  ),
                ),
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TwoLevelCategoryField extends StatelessWidget {
  final String label;
  final CategoryGroup selectedGroup;
  final SubCategory selectedSubCategory;
  final ValueChanged<CategoryGroup> onGroupChanged;
  final ValueChanged<SubCategory> onSubCategoryChanged;

  const _TwoLevelCategoryField({
    required this.label,
    required this.selectedGroup,
    required this.selectedSubCategory,
    required this.onGroupChanged,
    required this.onSubCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<CategoryGroup>(
                    value: selectedGroup,
                    isExpanded: true,
                    items: categoryGroups
                        .map(
                          (g) => DropdownMenuItem(
                            value: g,
                            child: Text(
                              g.labelZh,
                              style: TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
                                fontFamilyFallback:
                                    AppTextStyles.bodyFontFallback,
                                fontSize: 14,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) onGroupChanged(v);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<SubCategory>(
                    value: selectedSubCategory,
                    isExpanded: true,
                    items: selectedGroup.children
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              c.labelZh,
                              style: TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
                                fontFamilyFallback:
                                    AppTextStyles.bodyFontFallback,
                                fontSize: 14,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) onSubCategoryChanged(v);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
