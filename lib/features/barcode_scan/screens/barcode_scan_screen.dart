import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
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

  String _selectedCategory = 'Food';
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
        'category': 'Beverages',
      },
      '4006381333634': {
        'name': 'Whole Milk',
        'brand': 'Weihenstephan',
        'category': 'Dairy',
      },
      '7622210449235': {
        'name': 'Dark Chocolate 70%',
        'brand': 'Lindt',
        'category': 'Food',
      },
      '5000159407232': {
        'name': 'Olive Oil Extra Virgin',
        'brand': 'Filippo Berio',
        'category': 'Food',
      },
      '4902430735656': {
        'name': 'Soy Sauce',
        'brand': 'Kikkoman',
        'category': 'Spices',
      },
    };

    final product = mockProducts[barcode];
    if (product != null) {
      setState(() {
        _itemName = product['name'] as String;
        _brand = product['brand'] as String;
        _selectedCategory = product['category'] as String;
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
    if (_itemName.isEmpty) return;

    final newItem = Item(
      itemId: _uuid.v4(),
      familyId: 'family_vance',
      name: _itemName,
      brand: _brand,
      category: _selectedCategory,
      quantity: _quantity,
      maxQuantity: _quantity * 2,
      unit: 'units',
      location: _selectedLocation,
      expireDate: _estimatedExpiration,
      lowStockThreshold: 1,
      status: 'unopened',
      addedBy: 'user_eleanor',
      imageUrl:
          'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=200&h=200&fit=crop',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await ref.read(itemsNotifierProvider.notifier).addItem(newItem);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$_itemName added to archive!'),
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
                      onPressed: () => context.pop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.primary,
                      ),
                    ),
                    const Text(
                      'Archive Item',
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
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
                        const PopupMenuItem(
                          value: 'torch',
                          child: Row(
                            children: [
                              Icon(Icons.flash_on, size: 20),
                              SizedBox(width: 8),
                              Text('Toggle Flash'),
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
                      const Text(
                        'Point camera at barcode',
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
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
                              const Text(
                                'Match Confirmed',
                                style: TextStyle(
                                  fontFamily: AppTextStyles.headlineFont,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSecondaryFixedVariant,
                                ),
                              ),
                              Text(
                                'Barcode: $_scannedBarcode',
                                style: const TextStyle(
                                  fontFamily: AppTextStyles.bodyFont,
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
                        style: const TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _brand,
                        style: const TextStyle(
                          fontFamily: AppTextStyles.headlineFont,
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
                          _selectedCategory,
                          style: const TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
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
                  child: const Text(
                    'Edit Details',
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
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: _DropdownField(
                    label: 'Category',
                    value: _selectedCategory,
                    items: AppConstants.defaultCategories,
                    onChanged: (v) => setState(() => _selectedCategory = v!),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: _DropdownField(
                    label: 'Storage Location',
                    value: _selectedLocation,
                    items: AppConstants.defaultLocations,
                    onChanged: (v) => setState(() => _selectedLocation = v!),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: _QuantityStepper(
                    quantity: _quantity,
                    onChanged: (v) => setState(() => _quantity = v),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: _DatePickerField(
                    label: 'Estimated Expiration',
                    value: _estimatedExpiration,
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
                          child: const Text(
                            'Confirm & Archive',
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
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
                          child: const Center(
                            child: Text(
                              'Rescan Item',
                              style: TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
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
  final ValueChanged<String?> onChanged;
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppTextStyles.bodyFont,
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
                  .map((i) => DropdownMenuItem(value: i, child: Text(i)))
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
  final int quantity;
  final ValueChanged<int> onChanged;
  const _QuantityStepper({required this.quantity, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Quantity',
          style: TextStyle(
            fontFamily: AppTextStyles.bodyFont,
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
            style: const TextStyle(
              fontFamily: AppTextStyles.bodyFont,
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
  final ValueChanged<DateTime> onSelected;
  const _DatePickerField({
    required this.label,
    required this.value,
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
            style: const TextStyle(
              fontFamily: AppTextStyles.bodyFont,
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
                      : 'Select date',
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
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
