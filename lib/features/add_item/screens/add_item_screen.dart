import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/services/qwen_vision_service.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/features/add_item/providers/add_item_dependency_providers.dart';
import 'package:home_management_app/widgets/item_emoji_icon.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class AddItemScreen extends ConsumerStatefulWidget {
  final Item? item;
  final String? itemId;
  final bool autoStartImport;

  const AddItemScreen({
    super.key,
    this.item,
    this.itemId,
    this.autoStartImport = false,
  });

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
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
  bool _isScanning = false;
  Item? _loadedItem;
  bool _isLoadingItem = false;
  String? _pickedImagePath;

  bool get _requestedEdit => widget.item != null || widget.itemId != null;
  Item? get _editingItem => widget.item ?? _loadedItem;
  bool get _isEditing => _editingItem != null;
  bool get _isMissingEditTarget =>
      widget.item == null &&
      widget.itemId != null &&
      !_isLoadingItem &&
      _loadedItem == null;
  String? get _editableLocalImagePath {
    final currentPath = _pickedImagePath ?? _editingItem?.imageUrl;
    if (currentPath == null ||
        currentPath.isEmpty ||
        currentPath.startsWith('http')) {
      return null;
    }
    return currentPath;
  }

  Future<void> _pickImage() async {
    final s = S(ref.read(l10nProvider));
    final choice =
        await showModalBottomSheet<({ScanMode mode, ImageSource source})>(
          context: context,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  key: const Key('add_item_import_object_option'),
                  leading: const Icon(
                    Icons.camera_alt,
                    color: AppColors.primary,
                  ),
                  title: Text(s.addItemImportObjectTitle),
                  subtitle: Text(s.addItemImportObjectHint),
                  onTap: () => Navigator.pop(ctx, (
                    mode: ScanMode.object,
                    source: ImageSource.camera,
                  )),
                ),
                ListTile(
                  key: const Key('add_item_import_gallery_option'),
                  leading: const Icon(
                    Icons.photo_library,
                    color: AppColors.primary,
                  ),
                  title: Text(s.addItemImportGalleryTitle),
                  subtitle: Text(s.addItemImportGalleryHint),
                  onTap: () => Navigator.pop(ctx, (
                    mode: ScanMode.object,
                    source: ImageSource.gallery,
                  )),
                ),
                ListTile(
                  key: const Key('add_item_import_order_option'),
                  leading: const Icon(
                    Icons.receipt_long,
                    color: AppColors.primary,
                  ),
                  title: Text(s.addItemImportOrderTitle),
                  subtitle: Text(s.addItemImportOrderHint),
                  onTap: () => Navigator.pop(ctx, (
                    mode: ScanMode.order,
                    source: ImageSource.gallery,
                  )),
                ),
                ListTile(
                  key: const Key('add_item_import_receipt_option'),
                  leading: const Icon(
                    Icons.shopping_cart,
                    color: AppColors.primary,
                  ),
                  title: Text(s.addItemImportReceiptTitle),
                  subtitle: Text(s.addItemImportReceiptHint),
                  onTap: () => Navigator.pop(ctx, (
                    mode: ScanMode.receipt,
                    source: ImageSource.camera,
                  )),
                ),
              ],
            ),
          ),
        );
    if (choice == null) return;

    final XFile? picked;
    try {
      // Skip maxWidth for camera photos — native resize can SIGSEGV on Android 16.
      final maxWidth = choice.source == ImageSource.camera
          ? null
          : (choice.mode == ScanMode.order ? null : 800.0);
      picked = await ref
          .read(addItemImagePickerServiceProvider)
          .pickImage(source: choice.source, maxWidth: maxWidth);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.addItemPhotoFailed),
          backgroundColor: AppColors.tertiary,
        ),
      );
      return;
    }
    if (picked == null) return;

    final imagePath = picked.path;
    setState(() {
      _pickedImagePath = imagePath;
    });

    if (!mounted) return;
    context.push(
      '/batch-review',
      extra: {'imagePath': imagePath, 'scanMode': choice.mode.index},
    );
  }

  Future<void> _scanLabel() async {
    final s = S(ref.read(l10nProvider));
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: Text(s.addItemScanLabelCamera),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: AppColors.primary,
              ),
              title: Text(s.addItemScanLabelGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final picked = await ref
        .read(addItemImagePickerServiceProvider)
        .pickImage(source: source, maxWidth: 800);
    if (picked == null || !mounted) return;

    setState(() => _isScanning = true);

    try {
      final labelInfo = await ref
          .read(addItemVisionServiceProvider)
          .recognizeLabel(picked.path);
      if (!mounted) return;

      if (labelInfo.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.addItemScanLabelEmpty),
            backgroundColor: AppColors.tertiary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        return;
      }

      setState(() {
        if (labelInfo.produceDate != null) {
          _producedOn = labelInfo.produceDate;
        }
        if (labelInfo.expireDate != null) {
          _expiresBy = labelInfo.expireDate;
        }

        final parts = <String>[];
        if (labelInfo.origin != null) {
          parts.add('${s.originLabel}: ${labelInfo.origin}');
        }
        if (labelInfo.notes != null) {
          parts.add(labelInfo.notes!);
        }
        if (labelInfo.notes != null) parts.add(labelInfo.notes!);
        if (parts.isNotEmpty) {
          final existing = _notesController.text.trim();
          final newText = parts.join('\n');
          _notesController.text = existing.isEmpty
              ? newText
              : '$existing\n$newText';
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.addItemScanLabelDone),
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.commonError),
          backgroundColor: AppColors.tertiary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _replaceImageFromGallery() async {
    final picked = await ref
        .read(addItemImagePickerServiceProvider)
        .pickImage(source: ImageSource.gallery, maxWidth: 1600);
    if (picked == null || !mounted) return;
    setState(() => _pickedImagePath = picked.path);
  }

  Future<void> _cropEditableImage() async {
    final s = S(ref.read(l10nProvider));
    final sourcePath = _pickedImagePath ?? _editableLocalImagePath;
    if (sourcePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.editImageCropUnavailable),
          backgroundColor: AppColors.tertiary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final croppedPath = await ref
        .read(addItemCropServiceProvider)
        .cropWithUI(sourceImagePath: sourcePath, toolbarTitle: s.editImageCrop);
    if (croppedPath == null || !mounted) return;
    setState(() => _pickedImagePath = croppedPath);
  }

  Future<void> _showEditImageActions() async {
    final s = S(ref.read(l10nProvider));
    final canCrop = _pickedImagePath != null || _editableLocalImagePath != null;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: AppColors.primary,
              ),
              title: Text(s.editImageReplace),
              onTap: () => Navigator.pop(ctx, 'replace'),
            ),
            ListTile(
              leading: Icon(
                Icons.crop,
                color: canCrop ? AppColors.primary : AppColors.onSurfaceVariant,
              ),
              title: Text(s.editImageCrop),
              enabled: canCrop,
              onTap: canCrop ? () => Navigator.pop(ctx, 'crop') : null,
            ),
            ListTile(
              leading: const Icon(
                Icons.close,
                color: AppColors.onSurfaceVariant,
              ),
              title: Text(s.commonCancel),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;
    switch (action) {
      case 'replace':
        await _replaceImageFromGallery();
        break;
      case 'crop':
        await _cropEditableImage();
        break;
    }
  }

  void _applyPreferredLocationForCategory(String categoryKey) {
    _selectedLocation = ref
        .read(importPreferencesRepositoryProvider)
        .resolvePreferredLocation(category: categoryKey);
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _brandController = TextEditingController();
    _notesController = TextEditingController();
    _selectedGroup = categoryGroups.first;
    _selectedSubCategory = _selectedGroup.children.first;
    final importPrefs = ref
        .read(importPreferencesRepositoryProvider)
        .getPreferences();
    _applyPreferredLocationForCategory(_selectedSubCategory.key);
    _selectedUnit = importPrefs.unit ?? 'units';
    _quantity = 1;
    _maxQuantity = 10;
    _lowStockAlert = true;

    if (widget.item != null) {
      _initFromItem(widget.item!);
    } else if (widget.itemId != null) {
      _loadItemById(widget.itemId!);
    } else if (widget.autoStartImport) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _pickImage();
        }
      });
    }
  }

  void _initFromItem(Item item) {
    _nameController.text = item.name;
    _brandController.text = item.brand;
    _notesController.text = item.notes ?? '';

    final subCat = CategoryGroup.findByKey(item.category);
    if (subCat != null) {
      _selectedSubCategory = subCat;
      _selectedGroup = categoryGroups.firstWhere(
        (g) => g.children.any((child) => child.key == subCat.key),
        orElse: () => categoryGroups.first,
      );
    } else {
      _selectedGroup = categoryGroups.first;
      _selectedSubCategory = _selectedGroup.children.first;
    }

    _selectedLocation = AppConstants.defaultLocations.contains(item.location)
        ? item.location
        : ref
              .read(importPreferencesRepositoryProvider)
              .resolvePreferredLocation(category: _selectedSubCategory.key);

    _selectedUnit = AppConstants.defaultUnits.contains(item.unit)
        ? item.unit
        : AppConstants.defaultUnits.first;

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
    _brandController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Widget _buildAddModeHeader(S s) {
    return Column(
      children: [
        GestureDetector(
          key: const Key('add_item_import_card'),
          onTap: _pickImage,
          child: Container(
            height: 160,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outlineVariant, width: 1),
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
                      const SizedBox(height: 4),
                      Text(
                        s.addItemPhotoHint,
                        style: TextStyle(
                          fontFamily: AppTextStyles.bodyFont,
                          fontFamilyFallback: AppTextStyles.bodyFontFallback,
                          fontSize: 11,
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
                      onTap: () => setState(() => _pickedImagePath = null),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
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
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditModeHeader(S s) {
    final item = _editingItem;
    final displayImagePath = _pickedImagePath ?? item?.imageUrl;
    final hasImage = displayImagePath != null && displayImagePath.isNotEmpty;

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _showEditImageActions,
            child: Container(
              height: 160,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasImage)
                    (displayImagePath.startsWith('http')
                        ? Image.network(
                            displayImagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                item != null
                                ? ItemEmojiIcon(
                                    name: item.name,
                                    category: item.category,
                                    size: 80,
                                  )
                                : const Icon(
                                    Icons.inventory_2,
                                    size: 48,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                          )
                        : Image.file(
                            File(displayImagePath),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                item != null
                                ? ItemEmojiIcon(
                                    name: item.name,
                                    category: item.category,
                                    size: 80,
                                  )
                                : const Icon(
                                    Icons.inventory_2,
                                    size: 48,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                          ))
                  else if (item != null)
                    ItemEmojiIcon(
                      name: item.name,
                      category: item.category,
                      size: 80,
                    )
                  else
                    const Icon(
                      Icons.inventory_2,
                      size: 48,
                      color: AppColors.onSurfaceVariant,
                    ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.editImageTapHint,
                              style: TextStyle(
                                fontFamily: AppTextStyles.bodyFont,
                                fontFamilyFallback:
                                    AppTextStyles.bodyFontFallback,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: _isScanning ? null : _scanLabel,
            child: Container(
              height: 160,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.outlineVariant, width: 1),
              ),
              child: _isScanning
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.addItemScanLabelScanning,
                          style: TextStyle(
                            fontFamily: AppTextStyles.bodyFont,
                            fontFamilyFallback: AppTextStyles.bodyFontFallback,
                            fontSize: 12,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.document_scanner_outlined,
                          size: 36,
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.addItemScanLabel,
                          style: TextStyle(
                            fontFamily: AppTextStyles.headlineFont,
                            fontFamilyFallback:
                                AppTextStyles.headlineFontFallback,
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.addItemScanLabelHint,
                          textAlign: TextAlign.center,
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
          ),
        ),
      ],
    );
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
    final currentFamilyId = ref.read(currentFamilyIdProvider);
    final currentUserId = ref.read(currentUserIdProvider);
    final item = Item(
      itemId: _isEditing && editing != null
          ? editing.itemId
          : const Uuid().v4(),
      familyId: _isEditing && editing != null
          ? editing.familyId
          : currentFamilyId,
      name: name,
      brand: _brandController.text.trim(),
      category: _selectedSubCategory.key,
      quantity: _quantity,
      maxQuantity: _maxQuantity,
      unit: _selectedUnit,
      location: _selectedLocation,
      produceDate: _producedOn,
      expireDate: _expiresBy,
      lowStockThreshold: _lowStockAlert ? 1 : 0,
      status: _isEditing && editing != null ? editing.status : 'unopened',
      addedBy: _isEditing && editing != null ? editing.addedBy : currentUserId,
      ownerId: _isEditing && editing != null ? editing.ownerId : 'family',
      imageUrl:
          _pickedImagePath ??
          (_isEditing && editing != null ? editing.imageUrl : null),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      barcode: _isEditing && editing != null ? editing.barcode : null,
      createdAt: _isEditing && editing != null ? editing.createdAt : now,
      updatedAt: now,
    );

    try {
      if (_requestedEdit && editing == null) {
        throw StateError(s.detailNotFound);
      }

      if (_isEditing) {
        await ref.read(itemsNotifierProvider.notifier).updateItem(item);
      } else {
        await ref.read(itemsNotifierProvider.notifier).addItem(item);
      }

      await ref
          .read(importPreferencesRepositoryProvider)
          .savePreferences(location: _selectedLocation, unit: _selectedUnit);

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
        // Return to where the user came from instead of forcing inventory
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.inventory);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.commonErrorWithDetails(e)),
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

    if (_isMissingEditTarget) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 56,
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.detailNotFound,
                    style: const TextStyle(
                      fontFamily: AppTextStyles.headlineFont,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.commonGoHome,
                    style: const TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontSize: 14,
                      color: AppColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.inventory);
                      }
                    },
                    child: Text(s.commonGoHome),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          key: const Key('add_item_scroll_view'),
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
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: _isEditing
                    ? _buildEditModeHeader(s)
                    : _buildAddModeHeader(s),
              ),
            ),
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
                child: _FormTextField(
                  label: s.addItemBrand,
                  hint: s.addItemBrand,
                  controller: _brandController,
                  fieldKey: const Key('add_item_brand_field'),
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
                      if (!_isEditing) {
                        _applyPreferredLocationForCategory(
                          _selectedSubCategory.key,
                        );
                      }
                    });
                  },
                  onSubCategoryChanged: (c) {
                    setState(() {
                      _selectedSubCategory = c;
                      if (!_isEditing) {
                        _applyPreferredLocationForCategory(c.key);
                      }
                    });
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
                  items: AppConstants.defaultUnits,
                  displayLabels: {
                    'units': s.unitUnits,
                    'jars': s.unitJars,
                    'bottles': s.unitBottles,
                    'packs': s.unitPacks,
                    'liters': s.unitLiters,
                    'kg': s.unitKg,
                    'tablets': s.unitTablets,
                    'bags': s.unitBags,
                    'boxes': s.unitBoxes,
                    'cans': s.unitCans,
                  },
                  onChanged: (v) => setState(() => _selectedUnit = v),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _DatePickerField(
                            label: s.addItemProducedOn,
                            selectDateLabel: s.addItemSelectDate,
                            selectedDate: _producedOn,
                            formattedDate: _producedOn != null
                                ? s.formatDate(_producedOn!)
                                : null,
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                locale: ref.read(l10nProvider) == AppLang.zh
                                    ? const Locale('zh', 'CN')
                                    : const Locale('en'),
                                initialDate: _producedOn ?? DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                setState(() => _producedOn = date);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DatePickerField(
                            label: s.addItemExpiresBy,
                            selectDateLabel: s.addItemSelectDate,
                            selectedDate: _expiresBy,
                            formattedDate: _expiresBy != null
                                ? s.formatDate(_expiresBy!)
                                : null,
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                locale: ref.read(l10nProvider) == AppLang.zh
                                    ? const Locale('zh', 'CN')
                                    : const Locale('en'),
                                initialDate:
                                    _expiresBy ??
                                    DateTime.now().add(
                                      const Duration(days: 30),
                                    ),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2030),
                              );
                              if (date != null) {
                                setState(() => _expiresBy = date);
                              }
                            },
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
                  key: const Key('add_item_save_button'),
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

class _FormTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final Key? fieldKey;

  const _FormTextField({
    required this.label,
    required this.hint,
    required this.controller,
    this.fieldKey,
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
          key: fieldKey,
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
  final String? formattedDate;
  final VoidCallback onTap;

  const _DatePickerField({
    required this.label,
    required this.selectDateLabel,
    this.selectedDate,
    this.formattedDate,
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
                      ? (formattedDate ?? selectDateLabel)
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
