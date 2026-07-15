# Two-Phase Photo Import Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild photo/image-based import into a two-stage flow with ingestible-item date enforcement, guided detail enrichment, and a local-first recognition path with cloud fallback.

**Architecture:** Keep the existing add-item entry, but move import into a new session-driven flow coordinated by `ImportOrchestrator`. Persist final inventory in `Item`, keep workflow state in `ImportDraftItem`, and route stage-2 recognition through local OCR/barcode interfaces before cloud fallback. UI is split into rough import and detail enrichment with explicit progress, skip rules, and a wheel-style manual date picker.

**Tech Stack:** Flutter, Riverpod, GoRouter, Hive, existing DashScope-backed vision service, Flutter widget tests, local analyzer adapters behind provider interfaces.

---

## File Structure / Ownership Map

### Create
- `E:\Android_APP\home_management_app\lib\features\add_item\models\import_draft_item.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\services\import_date_parser.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\services\import_rules.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\services\import_orchestrator.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\providers\import_flow_providers.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\screens\two_phase_import_screen.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\widgets\import_stage_progress.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\widgets\import_detail_task_card.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\widgets\wheel_date_picker_sheet.dart`
- `E:\Android_APP\home_management_app\test\import_date_parser_test.dart`
- `E:\Android_APP\home_management_app\test\import_rules_test.dart`
- `E:\Android_APP\home_management_app\test\import_orchestrator_test.dart`
- `E:\Android_APP\home_management_app\test\two_phase_import_flow_test.dart`

### Modify
- `E:\Android_APP\home_management_app\lib\data\models\item.dart`
- `E:\Android_APP\home_management_app\lib\data\models\item_adapter.dart`
- `E:\Android_APP\home_management_app\lib\core\services\qwen_vision_service.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\providers\add_item_dependency_providers.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\screens\add_item_screen.dart`
- `E:\Android_APP\home_management_app\lib\features\add_item\screens\batch_review_screen.dart`
- `E:\Android_APP\home_management_app\lib\app.dart`
- `E:\Android_APP\home_management_app\lib\core\l10n\l10n_provider.dart`
- `E:\Android_APP\home_management_app\pubspec.yaml`
- `E:\Android_APP\home_management_app\test\add_item_flow_regression_test.dart`

---

### Task 1: Build the draft model, date parser, and rule engine

**Files:**
- Create: `E:\Android_APP\home_management_app\lib\features\add_item\models\import_draft_item.dart`
- Create: `E:\Android_APP\home_management_app\lib\features\add_item\services\import_date_parser.dart`
- Create: `E:\Android_APP\home_management_app\lib\features\add_item\services\import_rules.dart`
- Test: `E:\Android_APP\home_management_app\test\import_date_parser_test.dart`
- Test: `E:\Android_APP\home_management_app\test\import_rules_test.dart`

- [ ] **Step 1: Write failing parser tests**

```dart
test('produce date + shelf life derives expire date', () {
  final parsed = ImportDateParser.parseLines(const ['生产日期 2026年07月01日', '保质期12个月']);
  expect(parsed.produceDate, DateTime(2026, 7, 1));
  expect(parsed.shelfLifeText, '12个月');
  expect(parsed.expireDate, DateTime(2027, 7, 1));
});
```

- [ ] **Step 2: Write failing rule tests**

```dart
test('ingestible draft without dates cannot finalize', () {
  final draft = ImportDraftItem.rough(
    draftId: 'milk-1',
    name: 'Milk',
    category: 'Food_Staple',
    isIngestible: true,
  );
  expect(ImportRules.canFinalize(draft), isFalse);
  expect(ImportRules.canSkip(draft), isFalse);
});
```

- [ ] **Step 3: Run the tests to verify failure**

Run: `flutter test test/import_date_parser_test.dart test/import_rules_test.dart`
Expected: FAIL because parser/rules/draft model do not exist.

- [ ] **Step 4: Implement minimal production code**

```dart
class ImportDraftItem {
  const ImportDraftItem({required this.draftId, required this.name, required this.category, required this.isIngestible, this.produceDate, this.expireDate, this.shelfLifeText});
  final String draftId;
  final String name;
  final String category;
  final bool isIngestible;
  final DateTime? produceDate;
  final DateTime? expireDate;
  final String? shelfLifeText;
}

final class ImportRules {
  static bool canFinalize(ImportDraftItem draft) =>
      !draft.isIngestible || (draft.produceDate != null && (draft.expireDate != null || _canDeriveExpireDate(draft.shelfLifeText, draft.produceDate)));
}
```

- [ ] **Step 5: Re-run the tests and commit**

Run: `flutter test test/import_date_parser_test.dart test/import_rules_test.dart`
Expected: PASS.

```bash
git add test/import_date_parser_test.dart test/import_rules_test.dart lib/features/add_item/models/import_draft_item.dart lib/features/add_item/services/import_date_parser.dart lib/features/add_item/services/import_rules.dart
git commit -m "feat: add two-phase import rules foundation"
```
### Task 2: Extend persisted models and cloud label payloads

**Files:**
- Modify: `E:\Android_APP\home_management_app\lib\data\models\item.dart`
- Modify: `E:\Android_APP\home_management_app\lib\data\models\item_adapter.dart`
- Modify: `E:\Android_APP\home_management_app\lib\core\services\qwen_vision_service.dart`

- [ ] **Step 1: Add failing serialization coverage**

```dart
test('item keeps shelf life and date source in json', () {
  final item = Item(
    itemId: 'milk-1',
    familyId: 'family-1',
    name: 'Milk',
    category: 'Food_Staple',
    quantity: 1,
    maxQuantity: 1,
    location: 'fridge',
    addedBy: 'user-1',
    createdAt: DateTime(2026, 7, 12),
    updatedAt: DateTime(2026, 7, 12),
    produceDate: DateTime(2026, 7, 1),
    expireDate: DateTime(2026, 10, 1),
    shelfLifeText: '3个月',
    isIngestible: true,
    dateSource: ItemDateSource.derived,
  );
  expect(Item.fromJson(item.toJson()).shelfLifeText, '3个月');
});
```

- [ ] **Step 2: Add the new model fields and Hive slots**

```dart
enum ItemDateSource { recognized, derived, manual }

final String? shelfLifeText;
final String? ingredientsRawText;
final String? allergensRawText;
final bool isIngestible;
final ItemDateSource? dateSource;
```

```dart
writer
  ..writeByte(21)..write(obj.shelfLifeText)
  ..writeByte(22)..write(obj.ingredientsRawText)
  ..writeByte(23)..write(obj.allergensRawText)
  ..writeByte(24)..write(obj.isIngestible)
  ..writeByte(25)..write(obj.dateSource?.name);
```

- [ ] **Step 3: Expand `LabelInfo` to carry stage-2 detail fields**

```dart
class LabelInfo {
  const LabelInfo({this.produceDate, this.expireDate, this.shelfLifeText, this.ingredientsRawText, this.allergensRawText, this.origin, this.notes});
}
```

- [ ] **Step 4: Run impacted tests and commit**

Run: `flutter test test/import_date_parser_test.dart test/import_rules_test.dart`
Expected: PASS.

```bash
git add lib/data/models/item.dart lib/data/models/item_adapter.dart lib/core/services/qwen_vision_service.dart
git commit -m "feat: persist import detail metadata"
```

### Task 3: Add analyzer interfaces and the import orchestrator

**Files:**
- Modify: `E:\Android_APP\home_management_app\lib\features\add_item\providers\add_item_dependency_providers.dart`
- Create: `E:\Android_APP\home_management_app\lib\features\add_item\services\import_orchestrator.dart`
- Create: `E:\Android_APP\home_management_app\lib\features\add_item\providers\import_flow_providers.dart`
- Test: `E:\Android_APP\home_management_app\test\import_orchestrator_test.dart`

- [ ] **Step 1: Write failing orchestrator tests**

```dart
test('rough import marks ingestible drafts as needing detail', () async {
  final orchestrator = ImportOrchestrator(
    cloudVision: _FakeVisionService(results: const [RecognizedItem(name: 'Milk', category: 'Food_Staple', quantity: 1)]),
    localLabelAnalyzer: _FakeLocalLabelAnalyzer.empty(),
    barcodeAnalyzer: _FakeBarcodeAnalyzer.empty(),
  );
  final session = await orchestrator.startSession(imagePath: 'C:/tmp/milk.jpg', scanMode: ScanMode.object);
  expect(session.drafts.single.isIngestible, isTrue);
  expect(session.stage, ImportStage.rough);
});
```

- [ ] **Step 2: Add analyzer interfaces**

```dart
abstract interface class LocalLabelAnalyzer { Future<LabelInfo> analyzeLabel(String imagePath); }
abstract interface class BarcodeAnalyzer { Future<String?> scanBarcode(String imagePath); }
abstract interface class ImageQualityAnalyzer { Future<ImageQualityFeedback> inspect(String imagePath); }
```

- [ ] **Step 3: Implement the orchestrator/session skeleton**

```dart
class ImportSession {
  const ImportSession({required this.id, required this.stage, required this.scanMode, required this.drafts, this.currentDetailIndex = 0});
}

class ImportOrchestrator {
  Future<ImportSession> startSession({required String imagePath, required ScanMode scanMode}) async {
    final recognized = await _cloudVision.recognizeMultiple(imagePath, mode: scanMode);
    return ImportSession(id: _uuid.v4(), stage: ImportStage.rough, scanMode: scanMode, drafts: recognized.map(_toDraft).toList());
  }
}
```

- [ ] **Step 4: Expose Riverpod providers and make tests pass**

```dart
final importOrchestratorProvider = Provider<ImportOrchestrator>((ref) => ImportOrchestrator(
  cloudVision: ref.watch(addItemVisionServiceProvider),
  localLabelAnalyzer: ref.watch(localLabelAnalyzerProvider),
  barcodeAnalyzer: ref.watch(barcodeAnalyzerProvider),
  imageQualityAnalyzer: ref.watch(imageQualityAnalyzerProvider),
));
```

Run: `flutter test test/import_orchestrator_test.dart`
Expected: PASS.

```bash
git add lib/features/add_item/providers/add_item_dependency_providers.dart lib/features/add_item/services/import_orchestrator.dart lib/features/add_item/providers/import_flow_providers.dart test/import_orchestrator_test.dart
git commit -m "feat: add import orchestrator"
```
### Task 4: Route import entry into a dedicated two-phase flow screen

**Files:**
- Create: `E:\Android_APP\home_management_app\lib\features\add_item\screens\two_phase_import_screen.dart`
- Create: `E:\Android_APP\home_management_app\lib\features\add_item\widgets\import_stage_progress.dart`
- Modify: `E:\Android_APP\home_management_app\lib\app.dart`
- Modify: `E:\Android_APP\home_management_app\lib\features\add_item\screens\add_item_screen.dart`
- Modify: `E:\Android_APP\home_management_app\test\add_item_flow_regression_test.dart`
- Test: `E:\Android_APP\home_management_app\test\two_phase_import_flow_test.dart`

- [ ] **Step 1: Write failing navigation coverage**

```dart
testWidgets('gallery import opens /import-flow', (tester) async {
  // tap import -> gallery -> expect route target scaffold
  expect(find.text('two-phase-import'), findsOneWidget);
});
```

- [ ] **Step 2: Register `/import-flow` in `app.dart`**

```dart
GoRoute(
  path: '/import-flow',
  pageBuilder: (context, state) => CupertinoPage(
    child: SwipeBackWrapper(
      child: TwoPhaseImportScreen(
        imagePath: (state.extra! as Map<String, dynamic>)['imagePath'] as String,
        scanMode: ScanMode.values[(state.extra! as Map<String, dynamic>)['scanMode'] as int],
      ),
    ),
  ),
),
```

- [ ] **Step 3: Move `AddItemScreen` import actions to the new route**

```dart
context.push('/import-flow', extra: {'imagePath': picked.path, 'scanMode': choice.mode.index});
```

- [ ] **Step 4: Build the stage progress scaffold**

```dart
class ImportStageProgress extends StatelessWidget {
  const ImportStageProgress({required this.stageIndex, required this.totalStages, required this.title});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('步骤 $stageIndex / $totalStages  $title'),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: stageIndex / totalStages),
    ],
  );
}
```

- [ ] **Step 5: Re-run the navigation tests and commit**

Run: `flutter test test/add_item_flow_regression_test.dart test/two_phase_import_flow_test.dart`
Expected: PASS.

```bash
git add lib/app.dart lib/features/add_item/screens/add_item_screen.dart lib/features/add_item/screens/two_phase_import_screen.dart lib/features/add_item/widgets/import_stage_progress.dart test/add_item_flow_regression_test.dart test/two_phase_import_flow_test.dart
git commit -m "feat: add two-phase import route scaffold"
```

### Task 5: Implement rough-stage review, detail queue, and manual date fallback

**Files:**
- Modify: `E:\Android_APP\home_management_app\lib\features\add_item\screens\batch_review_screen.dart`
- Modify: `E:\Android_APP\home_management_app\lib\features\add_item\screens\two_phase_import_screen.dart`
- Create: `E:\Android_APP\home_management_app\lib\features\add_item\widgets\import_detail_task_card.dart`
- Create: `E:\Android_APP\home_management_app\lib\features\add_item\widgets\wheel_date_picker_sheet.dart`
- Modify: `E:\Android_APP\home_management_app\lib\core\l10n\l10n_provider.dart`
- Test: `E:\Android_APP\home_management_app\test\two_phase_import_flow_test.dart`

- [ ] **Step 1: Write failing detail-stage widget coverage**

```dart
testWidgets('multi-item detail stage shows 当前第 1 / 2 个 and blocks ingestible skip', (tester) async {
  expect(find.text('当前第 1 / 2 个'), findsOneWidget);
  expect(tester.widget<ElevatedButton>(find.text('跳过当前')).onPressed, isNull);
});
```

- [ ] **Step 2: Reuse `BatchReviewScreen` as rough-stage editor only**

```dart
Widget _buildRoughStage(ImportSession session) => BatchReviewScreen.roughStage(
  session: session,
  onContinue: () => ref.read(importSessionControllerProvider.notifier).advanceToDetail(),
);
```

- [ ] **Step 3: Add the stage-2 task card and queue progress UI**

```dart
class ImportDetailTaskCard extends StatelessWidget {
  const ImportDetailTaskCard({required this.draft, required this.currentIndex, required this.totalCount, required this.onScanDate, required this.onManualFill, required this.onSkip});
}
```

- [ ] **Step 4: Add wheel-style manual date entry defaulting to today**

```dart
Future<DateTime?> showWheelDatePickerSheet(BuildContext context, {DateTime? initialDate}) {
  final seed = initialDate ?? DateTime.now();
  return showModalBottomSheet<DateTime>(context: context, builder: (_) => WheelDatePickerSheet(initialDate: seed));
}
```

- [ ] **Step 5: Block ingestible completion without required dates**

```dart
if (!ImportRules.canFinalize(draft)) {
  showErrorSnackBar(context, s.importRequiredDateMessage);
  return;
}
```

- [ ] **Step 6: Run widget tests and commit**

Run: `flutter test test/two_phase_import_flow_test.dart`
Expected: PASS.

```bash
git add lib/features/add_item/screens/batch_review_screen.dart lib/features/add_item/screens/two_phase_import_screen.dart lib/features/add_item/widgets/import_detail_task_card.dart lib/features/add_item/widgets/wheel_date_picker_sheet.dart lib/core/l10n/l10n_provider.dart test/two_phase_import_flow_test.dart
git commit -m "feat: add detail enrichment queue and manual date fallback"
```
### Task 6: Prefer local analyzers in stage 2, finalize session saves, and verify

**Files:**
- Modify: `E:\Android_APP\home_management_app\pubspec.yaml`
- Modify: `E:\Android_APP\home_management_app\lib\features\add_item\providers\add_item_dependency_providers.dart`
- Modify: `E:\Android_APP\home_management_app\lib\features\add_item\services\import_orchestrator.dart`
- Modify: `E:\Android_APP\home_management_app\lib\features\add_item\screens\two_phase_import_screen.dart`
- Modify: `E:\Android_APP\home_management_app\lib\data\providers\items_provider.dart`
- Modify: `E:\Android_APP\home_management_app\docs\architecture\ai-import-flow.md`
- Test: `E:\Android_APP\home_management_app\test\import_orchestrator_test.dart`
- Test: `E:\Android_APP\home_management_app\test\add_item_flow_regression_test.dart`

- [ ] **Step 1: Add failing local-first orchestrator coverage**

```dart
test('detail scan prefers local OCR before cloud fallback', () async {
  final updated = await orchestrator.enrichDraftWithLabel(draft: ingestibleDraft, imagePath: 'C:/tmp/label.jpg');
  expect(updated.produceDate, DateTime(2026, 7, 1));
  expect(updated.expireDate, DateTime(2027, 7, 1));
});
```

- [ ] **Step 2: Add local dependencies and default adapters**

```yaml
dependencies:
  google_mlkit_text_recognition: <latest-compatible>
  mobile_scanner: <latest-compatible>
```

```dart
class MlKitLocalLabelAnalyzer implements LocalLabelAnalyzer {
  @override
  Future<LabelInfo> analyzeLabel(String imagePath) async {
    final text = await _recognizer.processImage(InputImage.fromFilePath(imagePath));
    return ImportDateParser.parseLines(text.blocks.expand((b) => b.lines.map((l) => l.text)).toList()).toLabelInfo();
  }
}
```

- [ ] **Step 3: Route stage-2 enrichment through local-first then cloud fallback**

```dart
Future<ImportDraftItem> enrichDraftWithLabel({required ImportDraftItem draft, required String imagePath}) async {
  final local = await _localLabelAnalyzer.analyzeLabel(imagePath);
  final mergedLocal = _mergeLabelInfo(draft, local);
  if (ImportRules.canFinalize(mergedLocal) || !mergedLocal.isIngestible) return mergedLocal;
  final cloud = await _cloudVision.recognizeLabel(imagePath);
  return _mergeLabelInfo(mergedLocal, cloud);
}
```

- [ ] **Step 4: Finalize sessions with required-field guards**

```dart
Future<SaveImportResult> finalizeSession(ImportSession session) async {
  final blocked = session.drafts.where((d) => d.isIngestible && !ImportRules.canFinalize(d)).toList();
  if (blocked.isNotEmpty) return SaveImportResult.blocked(blocked);
  final savable = session.drafts.where((d) => !d.skipped && (!d.isIngestible || ImportRules.canFinalize(d)));
  for (final draft in savable) {
    await _items.saveImportedDraft(_toItem(draft));
  }
  return SaveImportResult.success(savedCount: savable.length);
}
```

- [ ] **Step 5: Run focused tests, full tests, then commit**

Run: `flutter test test/import_orchestrator_test.dart test/two_phase_import_flow_test.dart test/add_item_flow_regression_test.dart`
Expected: PASS.

Run: `flutter test`
Expected: PASS.

```bash
git add pubspec.yaml lib/features/add_item/providers/add_item_dependency_providers.dart lib/features/add_item/services/import_orchestrator.dart lib/features/add_item/screens/two_phase_import_screen.dart lib/data/providers/items_provider.dart docs/architecture/ai-import-flow.md
git commit -m "feat: finalize local-first two-phase import flow"
```

---

## Self-Review Checklist

- Spec coverage: tasks cover the two stages, single/multi-item progress, ingestible blocking, manual wheel picker fallback, persisted `shelfLifeText`, optional allergen capture, and local-first recognition.
- Placeholder scan: the only placeholder is `<latest-compatible>` for package pinning; resolve it at execution time against the current Flutter toolchain.
- Type consistency: keep `ImportDraftItem`, `ImportRules`, `ImportOrchestrator`, `ImportSession`, `ImportStage`, and `ItemDateSource` names consistent across all edits and tests.
