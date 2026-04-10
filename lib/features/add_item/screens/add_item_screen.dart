import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/core/services/glm_vision_service.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class AddItemScreen extends ConsumerStatefulWidget {
  final Item? item;
  final String? itemId;

  const AddItemScreen({super.key, this.item, this.itemId});

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _notesController;
  late CategoryGroup _selectedGroup;
  late SubCategory _selectedSubCategory;
  late String _selectedLocation;
  late String _selectedUnit;
  late int _quantity;
  late int _maxQuantity;
  late bool _lowStockAlert;
  DateTime? _producedOn;
  DateTime? _expiresBy;
  bool _isSaving = false;
  bool _isRecognizing = false;
  Item? _loadedItem;
  bool _isLoadingItem = false;
  String? _pickedImagePath;

  bool get _isEditing => widget.item != null || widget.itemId != null;
  Item? get _editingItem => widget.item ?? _loadedItem;

  Future<void> _pickImage() async {
    final mode = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text('物品拍照'),
              subtitle: const Text('拍摄实物自动识别'),
              onTap: () => Navigator.pop(ctx, 0),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long, color: AppColors.primary),
              title: const Text('订单截图'),
              subtitle: const Text('电商订单截图自动识别'),
              onTap: () => Navigator.pop(ctx, 1),
            ),
            ListTile(
              leading: const Icon(
                Icons.shopping_cart,
                color: AppColors.primary,
              ),
              title: const Text('购物小票'),
              subtitle: const Text('购物小票/收据自动识别'),
              onTap: () => Navigator.pop(ctx, 2),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: AppColors.primary,
              ),
              title: const Text('从相册选择'),
              subtitle: const Text('从相册选择图片识别'),
              onTap: () => Navigator.pop(ctx, 3),
            ),
          ],
        ),
      ),
    );
    if (mode == null) return;

    final scanMode = ScanMode.values[mode.clamp(0, 2)];
    final source = mode == 3 ? ImageSource.gallery : ImageSource.camera;

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, maxWidth: 800);
    if (picked == null) return;

    if (!context.mounted) return;
    context.push(
      '/batch-review',
      extra: {'imagePath': picked.path, 'scanMode': scanMode.index},
    );
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _notesController = TextEditingController();
    _selectedGroup = categoryGroups.first;
    _selectedSubCategory = _selectedGroup.children.first;
    _selectedLocation = 'Kitchen';
    _selectedUnit = 'units';
    _quantity = 1;
    _maxQuantity = 10;
    _lowStockAlert = true;

    if (widget.item != null) {
      _initFromItem(widget.item!);
    } else if (widget.itemId != null) {
      _loadItemById(widget.itemId!);
    }
  }

  void _initFromItem(Item item) {
    _nameController.text = item.name;
    _notesController.text = item.notes ?? '';
    final subCat = CategoryGroup.findByKey(item.category);
    if (subCat != null) {
      _selectedSubCategory = subCat;
      _selectedGroup = categoryGroups.firstWhere(
        (g) => g.children.contains(subCat),
        orElse: () => categoryGroups.first,
      );
    }
    _selectedLocation = item.location;
    _selectedUnit = item.unit.isNotEmpty ? item.unit : 'units';
    _quantity = item.quantity;
    _maxQuantity = item.maxQuantity;
    _lowStockAlert = item.lowStockThreshold > 0;
    _producedOn = item.produceDate;
    _expiresBy = item.expireDate;
  }

  Future<void> _loadItemById(String itemId) async {
    setState(() => _isLoadingItem = true);
    final repo = ref.read(itemRepositoryProvider);
    final item = repo.getById(itemId);
    if (mounted && item != null) {
      setState(() {
        _loadedItem = item;
        _isLoadingItem = false;
        _initFromItem(item);
      });
    } else if (mounted) {
      setState(() => _isLoadingItem = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveItem() async {
    final s = S(ref.read(l10nProvider));
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.addItemNameRequired),
          backgroundColor: AppColors.tertiary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final now = DateTime.now();
    final editing = _editingItem;
    final item = Item(
      itemId: _isEditing && editing != null
          ? editing.itemId
          : const Uuid().v4(),
      familyId: _isEditing && editing != null
          ? editing.familyId
          : 'family_vance',
      name: name,
      brand: _isEditing && editing != null ? editing.brand : '',
      category: _selectedSubCategory.key,
      quantity: _quantity,
      maxQuantity: _maxQuantity,
      unit: _selectedUnit,
      location: _selectedLocation,
      produceDate: _producedOn,
      expireDate: _expiresBy,
      lowStockThreshold: _lowStockAlert ? 1 : 0,
      status: _isEditing && editing != null ? editing.status : 'unopened',
      addedBy: _isEditing && editing != null ? editing.addedBy : 'user_eleanor',
      ownerId: _isEditing && editing != null ? editing.ownerId : 'family',
      imageUrl:
          _pickedImagePath ??
          (_isEditing && editing != null ? editing.imageUrl : null),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: _isEditing && editing != null ? editing.createdAt : now,
      updatedAt: now,
    );

    try {
      if (_isEditing) {
        await ref.read(itemsNotifierProvider.notifier).updateItem(item);
      } else {
        await ref.read(itemsNotifierProvider.notifier).addItem(item);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? s.addItemUpdated(item.name)
                  : s.addItemAdded(item.name),
            ),
            backgroundColor: AppColors.secondary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        context.go(AppRoutes.inventory);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.tertiary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));

    if (_isLoadingItem) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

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
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRoutes.home);
                        }
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      _isEditing ? s.editItemTitle : s.addItemTitle,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    if (_isEditing)
                      const SizedBox(width: 48)
                    else
                      IconButton(
                        onPressed: () => context.go(AppRoutes.barcodeScan),
                        icon: const Icon(
                          Icons.qr_code_scanner,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 160,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.outlineVariant,
                        width: 1,
                        style: BorderStyle.solid,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (_pickedImagePath != null)
                          Image.file(File(_pickedImagePath!), fit: BoxFit.cover)
                        else
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.camera_alt_outlined,
                                size: 40,
                                color: AppColors.onSurfaceVariant,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.addItemPhoto,
                                style: TextStyle(
                                  fontFamily: AppTextStyles.headlineFont,
                                  fontFamilyFallback:
                                      AppTextStyles.headlineFontFallback,
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        if (_pickedImagePath != null)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _pickedImagePath = null),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black45,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        if (_isRecognizing)
                          Container(
                            color: Colors.black38,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(color: Colors.white),
                                const SizedBox(height: 12),
                                Text(
                                  'AI 识别中...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: AppTextStyles.bodyFont,
                                    fontFamilyFallback:
                                        AppTextStyles.bodyFontFallback,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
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
            ),
            if (!_isEditing) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _QuickActionTile(
                          icon: Icons.qr_code_scanner,
                          label: s.addItemScanBarcode,
                          onTap: () => context.go(AppRoutes.barcodeScan),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionTile(
                          icon: Icons.mic,
                          label: s.addItemVoiceEntry,
                          onTap: () => context.go(AppRoutes.voiceEntry),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: _FormTextField(
                  label: s.addItemName,
                  hint: s.addItemNameHint,
                  controller: _nameController,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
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
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: _DropdownField(
                  label: s.addItemLocation,
                  value: _selectedLocation,
                  items: AppConstants.defaultLocations,
                  displayLabels: {
                    for (final loc in AppConstants.defaultLocations)
                      loc: s.location(loc),
                  },
                  onChanged: (v) => setState(() => _selectedLocation = v),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    Text(
                      s.addItemQuantity,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    _QuantityStepper(
                      value: _quantity,
                      onDecrement: () => setState(
                        () => _quantity = (_quantity - 1).clamp(1, 999),
                      ),
                      onIncrement: () => setState(
                        () => _quantity = (_quantity + 1).clamp(1, 999),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: _DropdownField(
                  label: s.addItemUnit,
                  value: _selectedUnit,
                  items: const [
                    'units',
                    'jars',
                    'bottles',
                    'packs',
                    'liters',
                    'kg',
                    'tablets',
                  ],
                  displayLabels: {
                    'units': s.unitUnits,
                    'jars': s.unitJars,
                    'bottles': s.unitBottles,
                    'packs': s.unitPacks,
                    'liters': s.unitLiters,
                    'kg': s.unitKg,
                    'tablets': s.unitTablets,
                  },
                  onChanged: (v) => setState(() => _selectedUnit = v),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: _DatePickerField(
                        label: s.addItemProducedOn,
                        selectDateLabel: s.addItemSelectDate,
                        selectedDate: _producedOn,
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _producedOn ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) setState(() => _producedOn = date);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DatePickerField(
                        label: s.addItemExpiresBy,
                        selectDateLabel: s.addItemSelectDate,
                        selectedDate: _expiresBy,
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate:
                                _expiresBy ??
                                DateTime.now().add(const Duration(days: 30)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2030),
                          );
                          if (date != null) setState(() => _expiresBy = date);
                        },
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
                  s.addItemAdditional,
                  style: const TextStyle(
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
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.addItemLowStockAlert,
                        style: const TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontSize: 14,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Switch(
                        value: _lowStockAlert,
                        onChanged: (v) => setState(() => _lowStockAlert = v),
                        activeThumbColor: AppColors.secondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: s.addItemNotes,
                    labelStyle: const TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: AppColors.onSurfaceVariant,
                    ),
                    hintText: s.addItemNotesHint,
                    filled: true,
                    fillColor: AppColors.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 100),
                child: GestureDetector(
                  onTap: _isSaving ? null : _saveItem,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: _isSaving
                          ? AppColors.primary.withValues(alpha: 0.5)
                          : AppColors.primary,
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
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.onPrimary,
                              ),
                            )
                          : Text(
                              _isEditing ? s.addItemUpdate : s.addItemCommit,
                              style: const TextStyle(
                                fontFamily: AppTextStyles.headlineFont,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                fontStyle: FontStyle.italic,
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

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.outlineVariant, width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;

  const _FormTextField({
    required this.label,
    required this.hint,
    required this.controller,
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
            letterSpacing: 1.2,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: AppColors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final Map<String, String>? displayLabels;
  final ValueChanged<String> onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    this.displayLabels,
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
            letterSpacing: 1.2,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(
                    displayLabels != null
                        ? (displayLabels![item] ?? item)
                        : item,
                    style: const TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontSize: 14,
                      color: AppColors.onSurface,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _QuantityStepper({
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onDecrement,
            icon: const Icon(Icons.remove, size: 18),
            color: AppColors.primary,
          ),
          SizedBox(
            width: 40,
            child: Center(
              child: Text(
                '$value',
                style: const TextStyle(
                  fontFamily: AppTextStyles.headlineFont,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onIncrement,
            icon: const Icon(Icons.add, size: 18),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final String selectDateLabel;
  final DateTime? selectedDate;
  final VoidCallback onTap;

  const _DatePickerField({
    required this.label,
    required this.selectDateLabel,
    this.selectedDate,
    required this.onTap,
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
            letterSpacing: 1.2,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDate != null
                      ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                      : selectDateLabel,
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontSize: 14,
                    color: selectedDate != null
                        ? AppColors.onSurface
                        : AppColors.onSurfaceVariant,
                  ),
                ),
                const Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ],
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
          style: const TextStyle(
            fontFamily: AppTextStyles.bodyFont,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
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
                  color: AppColors.surfaceContainerLow,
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
                              style: const TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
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
                  color: AppColors.surfaceContainerLow,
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
                              style: const TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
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
