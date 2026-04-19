import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/services/glm_vision_service.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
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
  Object? _error;
  String? _bulkLocation;
  String? _bulkUnit;

  @override
  void initState() {
    super.initState();
    _recognize();
  }

  Future<void> _recognize() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await GlmVisionService.recognizeMultiple(
        widget.imagePath,
        mode: widget.scanMode,
      );
      if (!mounted) return;
      final importPreferencesRepository = ref.read(
        importPreferencesRepositoryProvider,
      );
      setState(() {
        _items = results.map((r) {
          final category =
              r.category ??
              (categoryGroups.isNotEmpty && categoryGroups.first.children.isNotEmpty
                  ? categoryGroups.first.children.first.key
                  : 'Food_Staple');
          final location = importPreferencesRepository.resolvePreferredLocation(
            itemName: r.name,
            category: category,
          );
          return _EditableItem.fromRecognized(
            r,
            imagePath: widget.imagePath,
            location: location,
          );
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  bool get _hasPendingReview => _items.any((item) => !item.isReady);

  void _applyBulkLocation(String location) {
    setState(() {
      _items = [
        for (final item in _items)
          item.copyWith(location: location),
      ];
    });
  }

  void _applyBulkUnit(String unit) {
    setState(() {
      _bulkUnit = unit;
      _items = [
        for (final item in _items)
          item.copyWith(unit: unit, needsUnitReview: false),
      ];
    });
  }

  Future<void> _saveAll({required bool continueImport}) async {
    final s = S(ref.read(l10nProvider));
    if (_hasPendingReview) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.batchReviewResolvePending),
          backgroundColor: AppColors.tertiary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final currentFamilyId = ref.read(currentFamilyIdProvider);
    final currentUserId = ref.read(currentUserIdProvider);
    final now = DateTime.now();
    final notifier = ref.read(itemsNotifierProvider.notifier);

    try {
      // Persist the source image to app documents so it survives cache cleanup
      String? persistedImagePath;
      final sourceFile = File(widget.imagePath);
      if (await sourceFile.exists()) {
        final appDir = await getApplicationDocumentsDirectory();
        final imagesDir = Directory('${appDir.path}/item_images');
        if (!await imagesDir.exists()) {
          await imagesDir.create(recursive: true);
        }
        final ext = widget.imagePath.split('.').last;
        final destPath = '${imagesDir.path}/${const Uuid().v4()}.$ext';
        await sourceFile.copy(destPath);
        persistedImagePath = destPath;
      }

      final models = _items.map((item) {
        return Item(
          itemId: const Uuid().v4(),
          familyId: currentFamilyId,
          name: item.name,
          brand: item.brand,
          category: item.category,
          quantity: item.quantity,
          maxQuantity: item.quantity,
          unit: item.unit,
          location: item.location,
          lowStockThreshold: 1,
          status: 'unopened',
          addedBy: currentUserId,
          imageUrl: persistedImagePath,
          price: item.price,
          createdAt: now,
          updatedAt: now,
        );
      }).toList();

      await notifier.addItems(models);
      await ref
          .read(importPreferencesRepositoryProvider)
          .savePreferences(
            location: _bulkLocation ?? (_items.isNotEmpty ? _items.first.location : null),
            unit: _bulkUnit ?? (_items.isNotEmpty ? _items.first.unit : null),
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.batchReviewSaved(_items.length)),
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      if (continueImport) {
        _showImportPicker();
      } else {
        context.go(AppRoutes.inventory);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.commonError),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _showImportPicker() async {
    final s = S(ref.read(l10nProvider));
    final choice = await showModalBottomSheet<({ScanMode mode, ImageSource source})>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: Text(s.addItemImportObjectTitle),
              subtitle: Text(s.addItemImportObjectHint),
              onTap: () => Navigator.pop(ctx, (mode: ScanMode.object, source: ImageSource.camera)),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.primary),
              title: Text(s.addItemImportGalleryTitle),
              subtitle: Text(s.addItemImportGalleryHint),
              onTap: () => Navigator.pop(ctx, (mode: ScanMode.object, source: ImageSource.gallery)),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long, color: AppColors.primary),
              title: Text(s.addItemImportOrderTitle),
              subtitle: Text(s.addItemImportOrderHint),
              onTap: () => Navigator.pop(ctx, (mode: ScanMode.order, source: ImageSource.gallery)),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart, color: AppColors.primary),
              title: Text(s.addItemImportReceiptTitle),
              subtitle: Text(s.addItemImportReceiptHint),
              onTap: () => Navigator.pop(ctx, (mode: ScanMode.receipt, source: ImageSource.camera)),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: choice.source, maxWidth: 800);
    if (picked == null || !mounted) return;

    context.go(AppRoutes.inventory);
    context.push(
      '/batch-review',
      extra: {'imagePath': picked.path, 'scanMode': choice.mode.index},
    );
  }

  void _editItem(int index) {
    final s = S(ref.read(l10nProvider));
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
    String location = AppConstants.defaultLocations.contains(item.location)
        ? item.location
        : AppConstants.defaultLocationForCategory(item.category);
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
                s.editItemTitle,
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
                  labelText: s.addItemName,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: brandCtrl,
                decoration: InputDecoration(
                  labelText: s.detailUnknownBrand,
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
                      initialValue: selectedGroup,
                      decoration: InputDecoration(
                        labelText: s.inventoryCategory,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: categoryGroups
                          .map(
                            (g) => DropdownMenuItem(
                              value: g,
                              child: Text(s.category(g.key)),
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
                      initialValue: selectedSubCategory,
                      decoration: InputDecoration(
                        labelText: s.addItemSubcategory,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: selectedGroup.children
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(s.category(c.key)),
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
                      initialValue: quantity,
                      decoration: InputDecoration(
                        labelText: s.addItemQuantity,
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
                      initialValue: unit,
                      decoration: InputDecoration(
                        labelText: s.addItemUnit,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: validUnits
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(s.unit(u)),
                            ),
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
                  labelText: '${s.commonUnitPrice} (¥)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: location,
                decoration: InputDecoration(
                  labelText: s.addItemLocation,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: AppConstants.defaultLocations
                    .map(
                      (l) => DropdownMenuItem(
                        value: l,
                        child: Text(s.location(l)),
                      ),
                    )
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
                        imagePath: item.imagePath,
                        price: double.tryParse(priceCtrl.text.trim()),
                        needsCategoryReview: false,
                        needsUnitReview: false,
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
                    s.commonSave,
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
                      _isLoading ? s.batchReviewLoading : s.batchReviewTitle(_items.length),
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _error is ApiNotConfiguredException
                              ? Icons.key_off
                              : _error is VisionNetworkException
                                  ? Icons.wifi_off
                                  : Icons.search_off,
                          size: 64,
                          color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _error is ApiNotConfiguredException
                              ? s.batchReviewApiNotConfigured
                              : _error is VisionNetworkException
                                  ? s.batchReviewNetworkError
                                  : s.batchReviewEmpty,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTextStyles.headlineFont,
                            fontFamilyFallback: AppTextStyles.headlineFontFallback,
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
                          ),
                        ),
                        if (_error is! ApiNotConfiguredException) ...[
                          const SizedBox(height: 8),
                          Text(
                            s.batchReviewEmptyHint,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback: AppTextStyles.bodyFontFallback,
                              fontSize: 13,
                              color: AppColors.onSurfaceVariant.withValues(alpha: 0.4),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        if (_error is ApiNotConfiguredException)
                          FilledButton.icon(
                            onPressed: () => context.push(AppRoutes.profile),
                            icon: const Icon(Icons.settings, size: 18),
                            label: Text(s.batchReviewGoToSettings),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          )
                        else
                          FilledButton.icon(
                            onPressed: _recognize,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(s.batchReviewRetry),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _bulkLocation,
                              decoration: InputDecoration(
                                labelText: s.batchReviewBulkLocation,
                              ),
                              items: AppConstants.defaultLocations
                                  .map(
                                    (location) => DropdownMenuItem(
                                      value: location,
                                      child: Text(s.location(location)),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  _applyBulkLocation(value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _bulkUnit,
                              decoration: InputDecoration(
                                labelText: s.batchReviewBulkUnit,
                              ),
                              items: AppConstants.defaultUnits
                                  .map(
                                    (unit) => DropdownMenuItem(
                                      value: unit,
                                      child: Text(s.unit(unit)),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  _applyBulkUnit(value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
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
                            color: item.isReady
                                ? AppColors.outlineVariant.withValues(alpha: 0.3)
                                : AppColors.tertiary.withValues(alpha: 0.5),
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
                                    '${s.category(item.category)}  ·  ${item.quantity} ${s.unit(item.unit)}${item.price != null ? '  ·  ¥${item.price!.toStringAsFixed(2)}' : ''}',
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.bodyFont,
                                      fontFamilyFallback:
                                          AppTextStyles.bodyFontFallback,
                                      fontSize: 12,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                  if (!item.isReady) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      item.reviewMessage(s),
                                      style: TextStyle(
                                        fontFamily: AppTextStyles.bodyFont,
                                        fontFamilyFallback:
                                            AppTextStyles.bodyFontFallback,
                                        fontSize: 11,
                                        color: AppColors.tertiary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(() => _items.removeAt(index)),
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: AppColors.onSurfaceVariant,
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
                  ],
                ),
              ),
            if (!_isLoading && _items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _isSaving
                          ? null
                          : () => _saveAll(continueImport: true),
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
                                  s.batchSaveAndContinue,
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
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _isSaving
                          ? null
                          : () => _saveAll(continueImport: false),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: Center(
                          child: Text(
                            s.batchSaveAndViewInventory,
                            style: TextStyle(
                              fontFamily: AppTextStyles.bodyFont,
                              fontFamilyFallback:
                                  AppTextStyles.bodyFontFallback,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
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

class _EditableItem {
  final String name;
  final String brand;
  final String category;
  final int quantity;
  final String unit;
  final String location;
  final String? imagePath;
  final double? price;
  final bool needsCategoryReview;
  final bool needsUnitReview;

  _EditableItem({
    required this.name,
    required this.brand,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.location,
    this.imagePath,
    this.price,
    this.needsCategoryReview = false,
    this.needsUnitReview = false,
  });

  bool get isReady => !needsCategoryReview && !needsUnitReview;

  String reviewMessage(S s) {
    if (needsCategoryReview && needsUnitReview) {
      return s.batchReviewReviewCategoryAndUnit;
    }
    if (needsCategoryReview) {
      return s.batchReviewReviewCategory;
    }
    if (needsUnitReview) {
      return s.batchReviewReviewUnit;
    }
    return '';
  }

  _EditableItem copyWith({
    String? name,
    String? brand,
    String? category,
    int? quantity,
    String? unit,
    String? location,
    String? imagePath,
    double? price,
    bool? needsCategoryReview,
    bool? needsUnitReview,
  }) {
    return _EditableItem(
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      location: location ?? this.location,
      imagePath: imagePath ?? this.imagePath,
      price: price ?? this.price,
      needsCategoryReview: needsCategoryReview ?? this.needsCategoryReview,
      needsUnitReview: needsUnitReview ?? this.needsUnitReview,
    );
  }

  factory _EditableItem.fromRecognized(
    RecognizedItem r, {
    required String location,
    String? imagePath,
  }) {
    final category =
        r.category ??
        (categoryGroups.isNotEmpty && categoryGroups.first.children.isNotEmpty
            ? categoryGroups.first.children.first.key
            : 'Food_Staple');
    final unit = r.unit ?? AppConstants.defaultUnits.first;
    return _EditableItem(
      name: r.name ?? S(AppLang.zh).commonUnknownItem,
      brand: r.brand ?? '',
      category: category,
      quantity: r.quantity ?? 1,
      unit: unit,
      location: location,
      imagePath: imagePath,
      price: r.price,
      needsCategoryReview: r.category == null,
      needsUnitReview: r.unit == null,
    );
  }
}
