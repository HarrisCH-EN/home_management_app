import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/services/qwen_vision_service.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:home_management_app/data/models/item_transaction.dart';
import 'package:home_management_app/data/providers/app_providers.dart';
import 'package:home_management_app/data/providers/items_provider.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/data/repositories/import_preferences_repository.dart';
import 'package:home_management_app/data/repositories/item_repository.dart';
import 'package:home_management_app/data/repositories/transaction_repository.dart';
import 'package:home_management_app/features/add_item/providers/add_item_dependency_providers.dart';
import 'package:home_management_app/features/add_item/screens/add_item_screen.dart';
import 'package:home_management_app/features/add_item/screens/batch_review_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(const {'app_lang': 'en'});
  });

  testWidgets('Gallery import uses injected picker and opens batch review', (
    WidgetTester tester,
  ) async {
    final itemRepo = _InMemoryItemRepository();
    final txRepo = _InMemoryTransactionRepository();
    final importPrefs = await _buildImportPreferencesRepository();
    final picker = _FakeImagePickerService(result: XFile('C:/tmp/import.jpg'));

    await _pumpRouterApp(
      tester,
      initialLocation: '/add',
      overrides: _defaultOverrides(
        itemRepo: itemRepo,
        txRepo: txRepo,
        importPrefs: importPrefs,
      )..add(addItemImagePickerServiceProvider.overrideWithValue(picker)),
      routes: [
        GoRoute(
          path: '/add',
          builder: (context, state) => const AddItemScreen(),
        ),
        GoRoute(
          path: '/batch-review',
          builder: (context, state) {
            final extra = state.extra! as Map<String, dynamic>;
            return Scaffold(body: Text('batch-review:${extra['imagePath']}'));
          },
        ),
        GoRoute(
          path: '/inventory',
          builder: (context, state) => const Scaffold(body: Text('inventory')),
        ),
      ],
    );

    await tester.tap(find.byKey(const Key('add_item_import_card')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add_item_import_gallery_option')));
    await tester.pumpAndSettle();

    expect(find.text('batch-review:C:/tmp/import.jpg'), findsOneWidget);
    expect(picker.requests.single.source, ImageSource.gallery);
  });

  testWidgets(
    'Editing a missing itemId shows not found and does not create a new item',
    (WidgetTester tester) async {
      final itemRepo = _InMemoryItemRepository();
      final txRepo = _InMemoryTransactionRepository();
      final importPrefs = await _buildImportPreferencesRepository();

      await _pumpRouterApp(
        tester,
        initialLocation: '/edit',
        overrides: _defaultOverrides(
          itemRepo: itemRepo,
          txRepo: txRepo,
          importPrefs: importPrefs,
        ),
        routes: [
          GoRoute(
            path: '/edit',
            builder: (context, state) =>
                const AddItemScreen(itemId: 'missing-item'),
          ),
          GoRoute(
            path: '/inventory',
            builder: (context, state) =>
                const Scaffold(body: Text('inventory')),
          ),
        ],
      );

      expect(find.text('Item not found'), findsOneWidget);
      expect(find.byKey(const Key('add_item_save_button')), findsNothing);
      expect(itemRepo.getAll(), isEmpty);
    },
  );

  testWidgets(
    'Manual add saves the item, preferences, and stock-in transaction',
    (WidgetTester tester) async {
      final itemRepo = _InMemoryItemRepository();
      final txRepo = _InMemoryTransactionRepository();
      final importPrefs = await _buildImportPreferencesRepository();

      await _pumpRouterApp(
        tester,
        initialLocation: '/add',
        overrides: _defaultOverrides(
          itemRepo: itemRepo,
          txRepo: txRepo,
          importPrefs: importPrefs,
        ),
        routes: [
          GoRoute(
            path: '/add',
            builder: (context, state) => const AddItemScreen(),
          ),
          GoRoute(
            path: '/inventory',
            builder: (context, state) =>
                const Scaffold(body: Text('inventory')),
          ),
        ],
      );

      await tester.enterText(find.byType(TextField).first, 'Coffee Beans');
      await tester.enterText(
        find.byKey(const Key('add_item_brand_field')),
        'Archive',
      );
      await _scrollToAndTap(
        tester,
        find.byKey(const Key('add_item_save_button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('inventory'), findsOneWidget);

      final savedItems = itemRepo.getAll();
      expect(savedItems, hasLength(1));
      final savedItem = savedItems.single;
      expect(savedItem.name, 'Coffee Beans');
      expect(savedItem.brand, 'Archive');

      final prefs = importPrefs.getPreferences();
      expect(prefs.location, savedItem.location);
      expect(prefs.unit, savedItem.unit);

      final transactions = txRepo.getAll();
      expect(transactions, hasLength(1));
      expect(transactions.single.itemId, savedItem.itemId);
      expect(transactions.single.quantity, 1);
      expect(transactions.single.source, TransactionSource.manual);
    },
  );

  testWidgets(
    'Editing an existing item updates it without creating a duplicate',
    (WidgetTester tester) async {
      final existing = _buildItem(
        itemId: 'item-1',
        name: 'Honey',
        brand: 'Wild Bloom',
        quantity: 1,
        maxQuantity: 2,
      );
      final itemRepo = _InMemoryItemRepository(seed: [existing]);
      final txRepo = _InMemoryTransactionRepository();
      final importPrefs = await _buildImportPreferencesRepository();

      await _pumpRouterApp(
        tester,
        initialLocation: '/edit',
        overrides: _defaultOverrides(
          itemRepo: itemRepo,
          txRepo: txRepo,
          importPrefs: importPrefs,
        ),
        routes: [
          GoRoute(
            path: '/edit',
            builder: (context, state) => const AddItemScreen(itemId: 'item-1'),
          ),
          GoRoute(
            path: '/inventory',
            builder: (context, state) =>
                const Scaffold(body: Text('inventory')),
          ),
        ],
      );

      await tester.enterText(find.byType(TextField).first, 'Raw Honey');
      await tester.enterText(
        find.byKey(const Key('add_item_brand_field')),
        'Bee Farm',
      );
      await _scrollToAndTap(
        tester,
        find.byKey(const Key('add_item_save_button')),
      );
      await tester.pumpAndSettle();

      final savedItems = itemRepo.getAll();
      expect(savedItems, hasLength(1));
      expect(savedItems.single.itemId, existing.itemId);
      expect(savedItems.single.name, 'Raw Honey');
      expect(savedItems.single.brand, 'Bee Farm');
    },
  );

  testWidgets(
    'Batch review saves imported items, merges duplicates, records transactions, and stores preferences',
    (WidgetTester tester) async {
      final existing = _buildItem(
        itemId: 'milk-1',
        name: 'Milk',
        brand: 'Farm Fresh',
        quantity: 1,
        maxQuantity: 2,
      );
      final itemRepo = _InMemoryItemRepository(seed: [existing]);
      final txRepo = _InMemoryTransactionRepository();
      final importPrefs = await _buildImportPreferencesRepository();
      final vision = _FakeVisionService(
        results: const [
          RecognizedItem(
            name: 'Milk',
            brand: 'Farm Fresh',
            category: 'Food_Staple',
            quantity: 2,
            unit: 'bottles',
            cropBox: NormalizedCropBox(x: 0.1, y: 0.1, width: 0.2, height: 0.2),
          ),
          RecognizedItem(
            name: 'Milk',
            brand: 'Farm Fresh',
            category: 'Food_Staple',
            quantity: 1,
            unit: 'bottles',
            cropBox: NormalizedCropBox(x: 0.4, y: 0.1, width: 0.2, height: 0.2),
          ),
        ],
      );
      final cropService = _FakeCropService(cropAndPersistResult: null);

      await _pumpRouterApp(
        tester,
        initialLocation: '/review',
        overrides:
            _defaultOverrides(
                itemRepo: itemRepo,
                txRepo: txRepo,
                importPrefs: importPrefs,
              )
              ..add(addItemVisionServiceProvider.overrideWithValue(vision))
              ..add(addItemCropServiceProvider.overrideWithValue(cropService)),
        routes: [
          GoRoute(
            path: '/review',
            builder: (context, state) => const BatchReviewScreen(
              imagePath: 'order-source.jpg',
              scanMode: ScanMode.order,
            ),
          ),
          GoRoute(
            path: '/inventory',
            builder: (context, state) =>
                const Scaffold(body: Text('inventory')),
          ),
        ],
      );

      await tester.tap(find.text('Save & View Inventory'));
      await tester.pumpAndSettle();

      expect(find.text('inventory'), findsOneWidget);
      expect(cropService.cropCalls, hasLength(2));

      final savedItems = itemRepo.getAll();
      expect(savedItems, hasLength(1));
      expect(savedItems.single.itemId, existing.itemId);
      expect(savedItems.single.quantity, 4);
      expect(savedItems.single.maxQuantity, 4);

      final transactions = txRepo.getAll();
      expect(transactions, hasLength(2));
      expect(transactions.map((tx) => tx.quantity).toList(), [2, 1]);
      expect(
        transactions.every((tx) => tx.source == TransactionSource.batchImport),
        isTrue,
      );

      final prefs = importPrefs.getPreferences();
      expect(prefs.location, savedItems.single.location);
      expect(prefs.unit, 'bottles');
    },
  );

  test(
    'ItemsNotifier merges duplicate manual adds and catches notification failures',
    () async {
      final existing = _buildItem(
        itemId: 'coffee-1',
        name: 'Coffee Beans',
        brand: 'Archive',
        quantity: 2,
        maxQuantity: 3,
      );
      final itemRepo = _InMemoryItemRepository(seed: [existing]);
      final txRepo = _InMemoryTransactionRepository();
      final scheduler = _FakeNotificationScheduler(failSchedule: true);
      final zoneErrors = <Object>[];

      await runZonedGuarded(
        () async {
          final container = ProviderContainer(
            overrides: [
              itemRepositoryProvider.overrideWithValue(itemRepo),
              transactionRepositoryProvider.overrideWithValue(txRepo),
              itemNotificationSchedulerProvider.overrideWithValue(scheduler),
            ],
          );
          addTearDown(container.dispose);

          await container
              .read(itemsNotifierProvider.notifier)
              .addItem(
                _buildItem(
                  itemId: 'incoming-1',
                  name: 'Coffee Beans',
                  brand: 'Archive',
                  quantity: 4,
                  maxQuantity: 4,
                ),
              );
          await Future<void>.delayed(const Duration(milliseconds: 10));
        },
        (error, stackTrace) {
          zoneErrors.add(error);
        },
      );

      expect(zoneErrors, isEmpty);
      expect(itemRepo.getAll(), hasLength(1));
      expect(itemRepo.getAll().single.itemId, existing.itemId);
      expect(itemRepo.getAll().single.quantity, 6);
      expect(itemRepo.getAll().single.maxQuantity, 6);
      expect(txRepo.getAll(), hasLength(1));
      expect(txRepo.getAll().single.quantity, 4);
      expect(scheduler.scheduledItems, hasLength(1));
    },
  );
}

Future<void> _pumpRouterApp(
  WidgetTester tester, {
  required String initialLocation,
  required List<Override> overrides,
  required List<RouteBase> routes,
}) async {
  final router = GoRouter(initialLocation: initialLocation, routes: routes);

  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  await tester.pumpAndSettle();
}

Future<void> _scrollToAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

List<Override> _defaultOverrides({
  required _InMemoryItemRepository itemRepo,
  required _InMemoryTransactionRepository txRepo,
  required ImportPreferencesRepository importPrefs,
}) {
  return [
    itemRepositoryProvider.overrideWithValue(itemRepo),
    transactionRepositoryProvider.overrideWithValue(txRepo),
    importPreferencesRepositoryProvider.overrideWithValue(importPrefs),
    currentUserIdProvider.overrideWith((ref) => 'user-1'),
    currentFamilyIdProvider.overrideWith((ref) => 'family-1'),
    itemNotificationSchedulerProvider.overrideWithValue(
      _FakeNotificationScheduler(),
    ),
  ];
}

Future<ImportPreferencesRepository> _buildImportPreferencesRepository() async {
  final repository = ImportPreferencesRepository();
  await repository.init();
  return repository;
}

Item _buildItem({
  required String itemId,
  required String name,
  required String brand,
  required int quantity,
  required int maxQuantity,
  String category = 'Food_Staple',
  String unit = 'units',
  String location = 'Pantry',
}) {
  final now = DateTime(2024, 1, 1);
  return Item(
    itemId: itemId,
    familyId: 'family-1',
    name: name,
    brand: brand,
    category: category,
    quantity: quantity,
    maxQuantity: maxQuantity,
    unit: unit,
    location: location,
    addedBy: 'user-1',
    createdAt: now,
    updatedAt: now,
  );
}

class _InMemoryItemRepository extends ItemRepository {
  _InMemoryItemRepository({List<Item> seed = const []}) {
    for (final item in seed) {
      _items[item.itemId] = item;
    }
  }

  final Map<String, Item> _items = <String, Item>{};

  @override
  Future<void> addItem(Item item) async {
    _items[item.itemId] = item;
  }

  @override
  Future<void> updateItem(Item item) async {
    _items[item.itemId] = item;
  }

  @override
  Future<void> deleteItem(String itemId) async {
    _items.remove(itemId);
  }

  @override
  List<Item> getAll() => _items.values.toList();

  @override
  Item? getById(String itemId) => _items[itemId];

  @override
  List<Item> getByCategory(String category) {
    return _items.values.where((item) => item.category == category).toList();
  }

  @override
  Item? findByName(String name, String category) {
    final normalizedName = normalize(name);
    for (final item in _items.values) {
      if (normalize(item.name) == normalizedName && item.category == category) {
        return item;
      }
    }
    return null;
  }

  @override
  Item? findByNameAndBrand(String name, String brand, String category) {
    final normalizedName = normalize(name);
    final normalizedBrand = normalize(brand);
    for (final item in _items.values) {
      if (normalize(item.name) == normalizedName &&
          normalize(item.brand) == normalizedBrand &&
          item.category == category) {
        return item;
      }
    }
    return null;
  }

  String normalize(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }
}

class _InMemoryTransactionRepository extends TransactionRepository {
  final List<ItemTransaction> _transactions = <ItemTransaction>[];

  @override
  Future<void> addTransaction(ItemTransaction tx) async {
    _transactions.add(tx);
  }

  @override
  List<ItemTransaction> listByItem(String itemId, {int limit = 10}) {
    return _transactions
        .where((tx) => tx.itemId == itemId)
        .take(limit)
        .toList();
  }

  @override
  List<ItemTransaction> getAll() => List<ItemTransaction>.from(_transactions);
}

class _FakeNotificationScheduler implements ItemNotificationScheduler {
  _FakeNotificationScheduler({this.failSchedule = false});

  final bool failSchedule;
  final List<Item> scheduledItems = <Item>[];
  final List<String> cancelledItemIds = <String>[];

  @override
  Future<void> scheduleForItem(Item item) async {
    scheduledItems.add(item);
    if (failSchedule) {
      throw StateError('schedule failed');
    }
  }

  @override
  Future<void> cancelForItem(String itemId) async {
    cancelledItemIds.add(itemId);
  }
}

class _FakeImagePickerService implements AddItemImagePickerService {
  _FakeImagePickerService({this.result});

  final XFile? result;
  final List<_ImagePickRequest> requests = <_ImagePickRequest>[];

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
  }) async {
    requests.add(_ImagePickRequest(source: source, maxWidth: maxWidth));
    return result;
  }
}

class _ImagePickRequest {
  const _ImagePickRequest({required this.source, required this.maxWidth});

  final ImageSource source;
  final double? maxWidth;
}

class _FakeVisionService implements AddItemVisionService {
  _FakeVisionService({this.results = const []});

  final List<RecognizedItem> results;

  @override
  Future<LabelInfo> recognizeLabel(String imagePath) async => const LabelInfo();

  @override
  Future<List<RecognizedItem>> recognizeMultiple(
    String imagePath, {
    ScanMode mode = ScanMode.object,
  }) async {
    return results;
  }
}

class _FakeCropService implements AddItemCropService {
  _FakeCropService({this.cropAndPersistResult});

  final String? cropAndPersistResult;
  final List<_CropRequest> cropCalls = <_CropRequest>[];

  @override
  Future<String?> cropAndPersist({
    required String sourceImagePath,
    required NormalizedCropBox cropBox,
    ScanMode mode = ScanMode.object,
    Iterable<NormalizedCropBox> siblingCropBoxes = const [],
    double? paddingFactor,
    int minSide = 20,
  }) async {
    cropCalls.add(
      _CropRequest(sourceImagePath: sourceImagePath, cropBox: cropBox),
    );
    return cropAndPersistResult;
  }

  @override
  Future<String?> cropWithUI({
    required String sourceImagePath,
    required String toolbarTitle,
  }) async {
    return null;
  }
}

class _CropRequest {
  const _CropRequest({required this.sourceImagePath, required this.cropBox});

  final String sourceImagePath;
  final NormalizedCropBox cropBox;
}
