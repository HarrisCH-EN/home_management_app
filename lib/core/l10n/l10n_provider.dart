import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLang { zh, en }

final l10nProvider = StateNotifierProvider<L10nNotifier, AppLang>((ref) {
  return L10nNotifier();
});

class L10nNotifier extends StateNotifier<AppLang> {
  L10nNotifier() : super(AppLang.zh) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('app_lang');
    if (lang == 'en') state = AppLang.en;
  }

  Future<void> setLang(AppLang lang) async {
    state = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', lang == AppLang.en ? 'en' : 'zh');
  }
}

class S {
  final AppLang lang;
  S(this.lang);

  bool get isZh => lang == AppLang.zh;

  // ── Common ──────────────────────────────────────────
  String get appTitle => isZh ? '传世档案' : 'The Heirloom Archive';
  String get commonSave => isZh ? '保存' : 'Save';
  String get commonEdit => isZh ? '编辑' : 'Edit';
  String get commonOk => isZh ? '确定' : 'OK';
  String get commonPrice => isZh ? '价格' : 'Price';
  String get commonUnitPrice => isZh ? '单价' : 'Unit Price';
  String get commonError => isZh ? '出错了' : 'Something went wrong';
  String commonErrorWithDetails(Object error) => isZh ? '出错了：$error' : 'Error: $error';
  String get commonUnknownFamily => isZh ? '未知家庭' : 'Unknown Family';
  String get commonUnknownItem => isZh ? '未知物品' : 'Unknown Item';
  String get commonUpdatedAvatar => isZh ? '头像已更新' : 'Avatar updated';
  String get commonExportedData => isZh ? '数据已导出' : 'Data exported';
  String get commonBackupUpdated => isZh ? '备份记录已更新' : 'Backup history updated';
  String get commonInvalidRouteData => isZh ? '路由数据无效' : 'Invalid route data';
  String get commonGoHome => isZh ? '返回首页' : 'Go home';
  String get commonBack => isZh ? '返回' : 'Back';
  String get commonCancel => isZh ? '取消' : 'Cancel';
  String get commonUndo => isZh ? '撤销' : 'Undo';
  String get commonConfirm => isZh ? '确认' : 'Confirm';
  String get commonAmount => isZh ? '数量' : 'Amount';
  String detailConsumeAmount(String name, int amount) =>
      isZh ? '$name -$amount' : '$name -$amount';
  String get detailConsumeTitle => isZh ? '选择消耗数量' : 'Select amount to consume';
  String get detailRecentActivity => isZh ? '最近动态' : 'Recent Activity';
  String get txStockIn => isZh ? '入库' : 'Stock In';
  String get txStockOut => isZh ? '出库' : 'Stock Out';
  String get txSourceManual => isZh ? '手动' : 'Manual';
  String get txSourceBatchImport => isZh ? 'AI导入' : 'AI Import';
  String get txSourceShoppingReceived => isZh ? '购物回流' : 'Shopping';
  String get txSourceQuickConsume => isZh ? '快捷消耗' : 'Quick';
  String get shoppingReceiveToInventory => isZh ? '收货入库' : 'Receive';
  String get shoppingReceiveConfirm => isZh ? '确认入库？' : 'Confirm receive?';
  String shoppingReceivedSuccess(String name, int qty) =>
      isZh ? '$name ×$qty 已入库' : '$name ×$qty received';
  String get shoppingAddToInventoryPrompt =>
      isZh ? '库存中未找到此物品，是否添加到库存？' : 'Item not found in inventory. Add it?';
  String get shoppingAddToInventory => isZh ? '添加到库存' : 'Add to Inventory';
  String get shoppingMarkPurchasedOnly => isZh ? '仅标记已购' : 'Mark purchased only';
  String get inventoryQuickConsume => isZh ? '已消耗' : 'Consumed';
  String get inventoryQuickAdd => isZh ? '已补货' : 'Restocked';
  String get navHome => isZh ? '首页' : 'HOME';
  String get navInventory => isZh ? '库存' : 'INVENTORY';
  String get navExplore => isZh ? '探索' : 'EXPLORE';
  String get navShopping => isZh ? '购物' : 'SHOPPING';
  String get navProfile => isZh ? '我的' : 'PROFILE';

  // ── Home ────────────────────────────────────────────
  String get homeGreeting => isZh ? '早上好，策展人' : 'Good Morning, Curator';
  String get homeSearchHint => isZh ? '搜索档案...' : 'Search the archive...';
  String get homeOverview => isZh ? '概览' : 'Overview';
  String get homeHealthyRate => isZh ? '状态良好占比' : 'Healthy Rate';
  String get homeAiImport => isZh ? 'AI拍照导入' : 'AI Import';
  String get homeAddItem => isZh ? '手动添加' : 'Manual Add';
  String get homeSoonExpire => isZh ? '即将过期' : 'Soon to Expire';
  String get homeLowStock => isZh ? '库存不足' : 'Low Stock';
  String get homeGreatValue => isZh ? '物超所值' : 'Great Value';
  String homeGreatValueCount(int n) => isZh ? '$n 件高价值物品' : '$n high-value items';
  String homeDaysOwned(int n) => isZh ? '持有 $n 天' : 'Owned $n days';
  String get homePerDay => isZh ? '/天' : '/day';
  String get homeDaysLeft => isZh ? '天' : 'days';
  String get homeStock => isZh ? '库存' : 'Stock';
  String get homeExpires => isZh ? '过期' : 'Expires';
  String get homeNoItems => isZh ? '暂无物品' : 'No items yet';
  String get homeStartByScanning =>
      isZh ? '点击下方拍照导入添加第一批物品' : 'Use AI photo import to add your first items';

  // ── Inventory ───────────────────────────────────────
  String get inventoryTitle => isZh ? '物品档案' : 'Pantry Archive';
  String get inventorySearchHint => isZh ? '搜索档案...' : 'Search the archive...';
  String get inventoryCategory => isZh ? '分类' : 'Category';
  String get inventoryAll => isZh ? '全部' : 'All';
  String get inventoryEdit => isZh ? '编辑' : 'Edit';
  String get inventoryDelete => isZh ? '删除' : 'Delete';
  String get inventoryDeleteTitle => isZh ? '删除物品' : 'Delete Item';
  String inventoryDeleteConfirm(String name) =>
      isZh ? '确定要删除"$name"吗？' : 'Are you sure you want to delete "$name"?';
  String get inventoryCancel => isZh ? '取消' : 'Cancel';
  String get inventoryEmpty =>
      isZh ? '暂无数据，快快去添加吧' : 'No data yet. Go add some items!';
  String get searchTitle => isZh ? '搜索' : 'Search';
  String get searchEmpty => isZh ? '未找到匹配物品' : 'No matching items';
  String get dashPlaceholder => '----';

  // ── Add / Edit Item ─────────────────────────────────
  String get addItemTitle => isZh ? '添加新物品' : 'Archive New Item';
  String get editItemTitle => isZh ? '编辑物品' : 'Edit Archive Item';
  String get addItemPhoto => isZh ? '拍照或导入图片' : 'Capture or Import Image';
  String get addItemPhotoHint =>
      isZh ? '支持实物、订单截图、小票与相册图片' : 'Supports object photos, order screenshots, receipts, and gallery images';
  String get addItemPhotoFailed =>
      isZh ? '拍照或选取图片失败，请检查相机权限' : 'Failed to capture or select photo. Please check camera permission.';
  String get originLabel => isZh ? '产地' : 'Origin';
  String get batchSaveAndContinue => isZh ? '保存并继续导入' : 'Save & Continue';
  String get batchSaveAndViewInventory => isZh ? '保存并查看库存' : 'Save & View Inventory';
  String get addItemName => isZh ? '物品名称' : 'Item Name';
  String get addItemBrand => isZh ? '品牌' : 'Brand';
  String get addItemNameHint => isZh ? '例如：野花蜂蜜' : 'e.g. Wildflower Honey';
  String get addItemCategory => isZh ? '分类' : 'Category';
  String get addItemLocation => isZh ? '存放位置' : 'Storage Location';
  String get addItemQuantity => isZh ? '数量' : 'Quantity';
  String get addItemUnit => isZh ? '单位' : 'Unit';
  String get addItemSubcategory => isZh ? '子分类' : 'Subcategory';
  String get addItemProducedOn => isZh ? '生产日期' : 'Produced On';
  String get addItemExpiresBy => isZh ? '过期日期' : 'Expires By';
  String get addItemSelectDate => isZh ? '选择日期' : 'Select date';
  String get addItemAdditional => isZh ? '附加信息' : 'Additional Archives';
  String get addItemLowStockAlert => isZh ? '低库存提醒' : 'Low Stock Alert';
  String get addItemNotes => isZh ? '来源与备注' : 'Provenance & Notes';
  String get addItemNotesHint =>
      isZh ? '来源说明，特殊备注...' : 'Origin story, special notes...';
  String get addItemCommit => isZh ? '存入档案' : 'Commit to Archive';
  String get addItemUpdate => isZh ? '更新档案' : 'Update Archive';
  String get addItemNameRequired =>
      isZh ? '请输入物品名称' : 'Please enter an item name';
  String addItemAdded(String name) =>
      isZh ? '$name 已存入档案！' : '$name added to archive!';
  String addItemUpdated(String name) =>
      isZh ? '$name 更新成功！' : '$name updated successfully!';
  String get addItemSaving => isZh ? '保存中...' : 'Saving...';
  String get addItemImportObjectTitle => isZh ? '拍照识别' : 'Camera Scan';
  String get addItemImportObjectHint => isZh ? '拍摄实物自动识别' : 'Photograph items to recognize';
  String get addItemImportGalleryTitle => isZh ? '相册识别' : 'Gallery Scan';
  String get addItemImportGalleryHint => isZh ? '从相册选择图片识别物品' : 'Pick a photo to recognize items';
  String get addItemImportOrderTitle => isZh ? '订单截图' : 'Order Screenshot';
  String get addItemImportOrderHint => isZh ? '从相册选择电商订单截图' : 'Pick an order screenshot from gallery';
  String get addItemImportReceiptTitle => isZh ? '小票识别' : 'Receipt Scan';
  String get addItemImportReceiptHint => isZh ? '拍摄或从相册选择购物小票' : 'Photograph or pick a receipt';
  String get addItemScanLabel => isZh ? '拍照补充信息' : 'Scan Label';
  String get addItemScanLabelHint => isZh ? '拍配料表/日期标签\n自动识别' : 'Scan labels for\ndates & details';
  String get addItemScanLabelScanning => isZh ? 'AI 识别中...' : 'Scanning...';
  String get addItemScanLabelDone => isZh ? '已识别并填入信息' : 'Info recognized and filled';
  String get addItemScanLabelEmpty => isZh ? '未能识别到有效信息' : 'No info recognized';
  String get addItemScanLabelCamera => isZh ? '拍照' : 'Camera';
  String get addItemScanLabelGallery => isZh ? '从相册选择' : 'Gallery';
  String get editImageReplace => isZh ? '从相册更换图片' : 'Replace from Gallery';
  String get editImageCrop => isZh ? '裁切图片' : 'Crop Image';
  String get editImageTapHint => isZh ? '点击编辑图片' : 'Tap to edit image';
  String get editImageCropUnavailable => isZh ? '当前图片暂不支持裁切，请先从相册更换' : 'Cropping is unavailable for this image. Replace it from the gallery first.';
  String get detailImagePreviewHint => isZh ? '点击查看大图' : 'Tap to view larger';
  String get detailImagePreviewClose => isZh ? '关闭' : 'Close';
  String get batchReviewLoading => isZh ? 'AI 识别中...' : 'AI is recognizing...';
  List<String> get batchReviewLoadingPhrases => isZh
      ? [
          '🤔 思考中...',
          '🧠 推理中...',
          '🔍 识别中...',
          '📊 分析中...',
          '📷 解读照片中...',
          '✨ 召唤视觉大模型...',
          '🎯 提取物品信息...',
          '💡 正在理解画面...',
        ]
      : [
          '🤔 Thinking...',
          '🧠 Reasoning...',
          '🔍 Recognizing...',
          '📊 Analyzing...',
          '📷 Interpreting photo...',
          '✨ Summoning vision AI...',
          '🎯 Extracting items...',
          '💡 Making sense of it...',
        ];
  String batchReviewTitle(int count) =>
      isZh ? '识别结果（$count 件物品）' : 'Recognition Results ($count items)';
  String get batchReviewEmpty => isZh ? '未识别到物品' : 'No items recognized';
  String get batchReviewBulkLocation => isZh ? '全部位置' : 'All Locations';
  String get batchReviewBulkUnit => isZh ? '全部单位' : 'All Units';
  String get batchReviewResolvePending =>
      isZh ? '请先处理所有待确认项' : 'Please resolve all pending items first';
  String batchReviewSaved(int count) =>
      isZh ? '已保存 $count 件物品' : '$count items saved';
  String get batchReviewReviewCategory =>
      isZh ? '需要确认分类' : 'Review category';
  String get batchReviewReviewUnit =>
      isZh ? '需要确认单位' : 'Review unit';
  String get batchReviewReviewCategoryAndUnit =>
      isZh ? '需要确认分类和单位' : 'Review category and unit';
  String get batchReviewApiNotConfigured =>
      isZh ? '请先在设置中配置 API Key' : 'Please configure API key in Settings';
  String get batchReviewGoToSettings => isZh ? '前往设置' : 'Go to Settings';
  String get batchReviewNetworkError => isZh ? '识别失败，请检查网络' : 'Recognition failed, check network';
  String get batchReviewRetry => isZh ? '点击重试' : 'Tap to retry';
  String get batchReviewEmptyHint =>
      isZh ? '换张更清晰的照片试试' : 'Try a clearer photo';
  String get batchReviewEditCrop => isZh ? '编辑裁切' : 'Edit crop';
  String get batchReviewNeedsCrop => isZh ? '待裁切' : 'Needs crop';
  String get batchReviewCropTitle => isZh ? '调整商品图' : 'Adjust product image';
  String get batchReviewCropFailed => isZh ? '裁剪失败，请重试' : 'Crop failed, please retry';
  String get statsRecommendationAction => isZh ? '应用建议' : 'Apply Recommendation';

  // Units
  String get unitUnits => isZh ? '件' : 'units';
  String get unitJars => isZh ? '罐' : 'jars';
  String get unitBottles => isZh ? '瓶' : 'bottles';
  String get unitPacks => isZh ? '包' : 'packs';
  String get unitLiters => isZh ? '升' : 'liters';
  String get unitKg => isZh ? '千克' : 'kg';
  String get unitTablets => isZh ? '片' : 'tablets';
  String get unitBags => isZh ? '袋' : 'bags';
  String get unitBoxes => isZh ? '盒' : 'boxes';
  String get unitCans => isZh ? '听' : 'cans';

  List<String> get unitList => [
    isZh ? '件' : 'units',
    isZh ? '罐' : 'jars',
    isZh ? '瓶' : 'bottles',
    isZh ? '包' : 'packs',
    isZh ? '升' : 'liters',
    isZh ? '千克' : 'kg',
    isZh ? '片' : 'tablets',
    isZh ? '袋' : 'bags',
    isZh ? '盒' : 'boxes',
    isZh ? '听' : 'cans',
  ];

  // ── Item Detail ─────────────────────────────────────
  String get detailArchiveTitle => isZh ? '物品档案' : 'Pantry Archive';
  String get detailNotFound => isZh ? '物品未找到' : 'Item not found';
  String get detailBackToInventory => isZh ? '返回库存' : 'Back to Inventory';
  String get detailUseOne => isZh ? '使用一件' : 'Use 1 Item';
  String get detailAddToList => isZh ? '加入清单' : 'Add to List';
  String get detailEdit => isZh ? '编辑' : 'Edit';
  String get detailVitalStats => isZh ? '核心数据' : 'Vital Statistics';
  String get detailStockLevel => isZh ? '库存水平' : 'Stock Level';
  String get detailFreshnessLock => isZh ? '新鲜度' : 'Freshness Lock';
  String get detailDaysLeft => isZh ? '天剩余' : 'days left';
  String get detailNoExpiry => isZh ? '无过期' : 'No expiry';
  String get detailCuratorInfo => isZh ? '策展人信息' : 'Curator Info';
  String get detailAdded => isZh ? '添加于' : 'Added';
  String get detailUsageHistory => isZh ? '使用记录' : 'Usage History';
  String get detailViewItemRegistered => isZh ? '物品已登记' : 'Item registered';
  String get detailStockChecked => isZh ? '库存已检查' : 'Stock checked';
  String get detailDetailsUpdated => isZh ? '详情已更新' : 'Details updated';
  String get detailViewFullLedger => isZh ? '查看完整记录' : 'View Full Ledger';
  String get detailUnknownBrand => isZh ? '未知品牌' : 'Unknown Brand';
  String get detailStocked =>
      isZh ? '${'PLACEHOLDER'}% 库存' : '${'PLACEHOLDER'}% Stocked';
  String detailStockedPct(int pct) => isZh ? '$pct% 库存' : '$pct% Stocked';
  String get detailComingSoon => isZh ? '开发中' : 'Coming Soon';
  String get detailComingSoonMsg =>
      isZh ? '此功能正在开发中，敬请期待。' : 'This feature is under development.';
  String get detailTitle => isZh ? '物品详情' : 'Item Details';
  String get detailBasicInfo => isZh ? '基本信息' : 'Basic Info';
  String get detailRecordInfo => isZh ? '记录信息' : 'Record Info';
  String get detailAddedBy => isZh ? '录入者' : 'Added by';
  String get detailCreatedAt => isZh ? '录入时间' : 'Created';
  String get detailUpdatedAt => isZh ? '更新时间' : 'Updated';
  String get detailDeleteItem => isZh ? '删除物品' : 'Delete Item';

  // ── Shopping ────────────────────────────────────────
  String get shoppingTitle => isZh ? '库存补货' : 'Pantry Replenishment';
  String get shoppingAddManual => isZh ? '手动添加' : 'Add Manual Item';
  String get shoppingAutoAdd => isZh ? '自动补充低库存' : 'Auto-Add Low Stock';
  String get shoppingDeleteTitle => isZh ? '删除项目' : 'Delete Item';
  String shoppingDeleteConfirm(String name) =>
      isZh ? '确定从清单中删除"$name"吗？' : 'Remove "$name" from the list?';
  String get shoppingCancel => isZh ? '取消' : 'Cancel';
  String get shoppingDelete => isZh ? '删除' : 'Delete';
  String get shoppingEmpty =>
      isZh ? '清单为空，点击上方添加' : 'List is empty. Tap above to add items.';
  String shoppingAwaiting(int count) =>
      isZh ? '$count 件待采购' : '$count items awaiting procurement';
  String get shoppingCurrentRequirements =>
      isZh ? '当前需求' : 'Current Requirements';
  String get shoppingProcuredArchived => isZh ? '已采购归档' : 'Procured & Archived';
  String get shoppingQty => isZh ? '数量' : 'Qty';
  String get shoppingArchivedThisMonth =>
      isZh ? '较上月 62%' : 'vs 62% last month';
  String get shoppingSelectFromInventory => isZh ? '从库存中选择' : 'Select from Inventory';
  String get shoppingSearchInventory => isZh ? '搜索库存物品...' : 'Search inventory items...';
  String get shoppingAlreadyAdded => isZh ? '已加入' : 'Added';
  String get shoppingConfirmAdd => isZh ? '确认添加' : 'Confirm Add';
  String shoppingSelectedCount(int n) => isZh ? '已选 $n 件' : '$n selected';
  String shoppingAutoAddResult(int n) => isZh ? '已自动添加 $n 件低库存物品' : 'Auto-added $n low stock items';
  String get shoppingAutoAddNone => isZh ? '没有需要补充的低库存物品' : 'No low stock items to add';
  String get shoppingEmptyTitle => isZh ? '清单是空的' : 'Nothing here yet';
  String get shoppingEmptyHint => isZh ? '点击上方按钮添加需要采购的物品' : 'Tap the buttons above to add items';
  String get shoppingInventoryEmpty => isZh ? '库存中暂无物品' : 'No items in inventory';
  String get shoppingPendingGroupTitle => isZh ? '待采购清单' : 'To Buy';
  String get shoppingCompletedGroupTitle => isZh ? '已采购清单' : 'Purchased';
  String get shoppingUncategorized => isZh ? '未分类' : 'Uncategorized';
  String get shoppingCompletionRate => isZh ? '完成率' : 'Completion';
  String get shoppingItemsUnit => isZh ? '项' : 'items';
  String shoppingGroupedCount(int count) => isZh ? '$count 项' : '$count items';
  String shoppingCompletionPercent(int percent) => isZh ? '$percent%' : '$percent%';

  // ── Explore ─────────────────────────────────────────
  String get exploreTitle => isZh ? '传世档案' : 'The Heirloom Archive';
  String get exploreQuickFilter => isZh ? '快速筛选：' : 'Quick Filter:';
  String get exploreAllArtifacts => isZh ? '全部档案' : 'All Artifacts';
  String get exploreRecentlyScanned => isZh ? '最近扫描' : 'Recently Scanned';
  String get exploreFragile => isZh ? '易碎品' : 'Fragile';
  String get exploreUncategorized => isZh ? '未分类' : 'Uncategorized';
  String get exploreOpenArchive => isZh ? '打开档案' : 'Open Archive';

  String exploreCategoryTitle(String key) {
    switch (key) {
      case 'Food':
        return isZh ? '食品' : 'Food';
      case 'Drinks':
        return isZh ? '饮品' : 'Drinks';
      case 'Medicine':
        return isZh ? '药品' : 'Medicine';
      case 'Home':
        return isZh ? '家居' : 'Home';
      case 'Pet':
        return isZh ? '宠物' : 'Pet';
      case 'Care':
        return isZh ? '个护' : 'Personal Care';
      case 'Clothing':
        return isZh ? '衣物' : 'Clothing';
      default:
        return key;
    }
  }

  String exploreCategorySubtitle(String key) {
    switch (key) {
      case 'Food':
        return isZh ? '主食、零食、调味品等' : 'Staples, snacks, seasonings & more';
      case 'Drinks':
        return isZh ? '茶、咖啡、酒水、果汁' : 'Tea, coffee, alcohol & juice';
      case 'Medicine':
        return isZh ? '药品、保健品、急救用品' : 'Drugs, supplements & first aid';
      case 'Home':
        return isZh ? '清洁、厨具、工具等' : 'Cleaning, kitchenware & tools';
      case 'Pet':
        return isZh ? '宠物食品与用品' : 'Pet food & supplies';
      case 'Care':
        return isZh ? '护肤品、洗护用品' : 'Skincare & wash products';
      case 'Clothing':
        return isZh ? '衣物、鞋子' : 'Garments & shoes';
      default:
        return key;
    }
  }

  String exploreItemCount(int count) => isZh ? '$count 件物品' : '$count items';

  String exploreVolume(int num, int section) => isZh
      ? '第$num卷 — 第${section.toString().padLeft(2, '0')}节'
      : 'Volume ${_roman(num)} — Section ${section.toString().padLeft(2, '0')}';

  String _roman(int n) {
    const map = {1: 'I', 2: 'II', 3: 'III', 4: 'IV', 5: 'V', 6: 'VI', 7: 'VII'};
    return map[n] ?? n.toString();
  }

  // ── Item Card extra ────────────────────────────────
  String get cardExpiryPrefix => isZh ? '过期' : 'Exp.';
  String get cardNoExpiryDate => isZh ? '无过期日期' : 'No expiry date';

  String monthName(int month) {
    const en = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    if (isZh) return '$month月';
    return en[month - 1];
  }

  String formatDate(DateTime date) {
    if (isZh) {
      return '${date.year}年${date.month.toString().padLeft(2, '0')}月${date.day.toString().padLeft(2, '0')}日';
    }
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String formatDateShort(DateTime date) {
    return '${date.day} ${monthName(date.month)}';
  }

  // ── Profile ─────────────────────────────────────────
  String get profileHeadOfHouse => isZh ? '家族主管' : 'Head of House';
  String get profileFamilyArchive => isZh ? '家族档案' : 'Family Archive';
  String profileActiveMembers(int count) =>
      isZh ? '$count 位活跃成员' : '$count Active Members';
  String get profileInviteMember => isZh ? '邀请新成员' : 'Invite New Member';
  String get profileContribution => isZh ? '档案贡献' : 'Archival Contribution';
  String get profileItemsRegistered => isZh ? '已登记物品' : 'Items Registered';
  String get profileSpending => isZh ? '支出' : 'Spending';
  String get profileWasteSaved => isZh ? '减少浪费' : 'Waste Saved';
  String get profileTools => isZh ? '档案工具' : 'Archive Tools';
  String get profileDataTools => isZh ? '数据与工具' : 'Data & Tools';
  String get profileAppSettings => isZh ? '应用设置' : 'App Settings';
  String get profileExportData => isZh ? '导出数据' : 'Export Data';
  String get profileExportFormat => isZh ? 'JSON / Excel' : 'JSON / Excel';
  String get profileCloudBackup => isZh ? '云端备份' : 'Cloud Backup';
  String get profileBackupHistory => isZh ? '历史记录' : 'History';
  String get profileTheme => isZh ? '主题偏好' : 'Theme Preferences';
  String get profileThemeLight => isZh ? '浅色' : 'Light';
  String get profileThemeDark => isZh ? '深色' : 'Dark';
  String get profileThemeSystem => isZh ? '跟随系统' : 'System';
  String get profileNotifications => isZh ? '通知设置' : 'Notification Settings';
  String get profileNotificationsEnabled =>
      isZh ? '启用库存提醒' : 'Enable Inventory Reminders';
  String get profileNotificationsLeadDays =>
      isZh ? '临期提前天数' : 'Days Before Expiry';
  String get profileNotificationsTime => isZh ? '提醒时间' : 'Reminder Time';
  String profileNotificationsLeadDaysValue(int days) =>
      isZh ? '提前 $days 天' : '$days days before';
  String get profileNotificationsSaved => isZh ? '通知设置已保存' : 'Notification settings saved';
  String get profileStatistics => isZh ? '月度统计' : 'Monthly Statistics';
  String get profileStoragePresets => isZh ? '存放预设' : 'Storage Presets';
  String get profileStoragePresetsHint =>
      isZh ? '按物品或分类设置默认位置' : 'Set default locations by item or category';
  String get profileStoragePresetsTitle =>
      isZh ? '存放预设' : 'Storage Presets';
  String get profileStoragePresetsDescription => isZh
      ? '物品预设优先，其次分类预设，最后才会回退到最近一次默认位置和系统推荐位置。'
      : 'Item presets take priority, then category presets, then your recent default and the system fallback.';
  String get profileStoragePresetsByItem =>
      isZh ? '按物品预设' : 'Item Presets';
  String get profileStoragePresetsByCategory =>
      isZh ? '按分类预设' : 'Category Presets';
  String get profileStoragePresetsAddItem =>
      isZh ? '新增物品预设' : 'Add Item Preset';
  String get profileStoragePresetsAddCategory =>
      isZh ? '新增分类预设' : 'Add Category Preset';
  String get profileStoragePresetsEmptyItem =>
      isZh ? '还没有物品预设' : 'No item presets yet';
  String get profileStoragePresetsEmptyCategory =>
      isZh ? '还没有分类预设' : 'No category presets yet';
  String get profileStoragePresetsItemName =>
      isZh ? '物品名称' : 'Item Name';
  String get profileStoragePresetsItemNameHint =>
      isZh ? '例如：牛奶、扳手' : 'e.g. milk, wrench';
  String get profileStoragePresetsChooseCategory =>
      isZh ? '选择分类' : 'Choose Category';
  String get profileStoragePresetsChooseLocation =>
      isZh ? '选择位置' : 'Choose Location';
  String get profileStoragePresetsDeleteTitle =>
      isZh ? '删除预设' : 'Delete Preset';
  String profileStoragePresetsDeleteItemConfirm(String name) =>
      isZh ? '确定删除“$name”的存放预设吗？' : 'Delete the storage preset for "$name"?';
  String profileStoragePresetsDeleteCategoryConfirm(String name) =>
      isZh ? '确定删除“$name”分类的存放预设吗？' : 'Delete the storage preset for category "$name"?';
  String get profileStoragePresetsSaved =>
      isZh ? '存放预设已保存' : 'Storage preset saved';
  String get profileStoragePresetsDeleted =>
      isZh ? '存放预设已删除' : 'Storage preset deleted';
  String get profileLanguage => isZh ? '语言' : 'Language';
  String get profileLanguageZh => isZh ? '中文' : 'Chinese';
  String get profileLanguageEn => isZh ? '英语' : 'English';
  String get profileSelectLanguage => isZh ? '选择语言' : 'Select Language';
  String get profileSignOut => isZh ? '退出登录' : 'Sign Out';
  String get profileSignOutConfirm =>
      isZh ? '确定要退出登录吗？' : 'Are you sure you want to sign out?';
  String get profileCancel => isZh ? '取消' : 'Cancel';
  String get profileSignOutAction => isZh ? '退出' : 'Sign Out';
  String get profileArchivistSince =>
      isZh ? '档案管理员 · 自 2023 年起' : 'Archivist since 2023';

  // ── Family ──────────────────────────────────────────
  String get familyTitle => isZh ? '家族档案' : 'Family Archive';
  String get familyYourCode => isZh ? '你的邀请码' : 'Your Invite Code';
  String get familyCopied => isZh ? '已复制到剪贴板' : 'Copied to clipboard';
  String get familyMembers => isZh ? '成员' : 'Members';
  String get familyYou => isZh ? '你' : 'YOU';
  String get familyAddMember => isZh ? '添加成员' : 'Add Member';
  String get familyMemberName => isZh ? '成员姓名' : 'Member Name';
  String get familyRole => isZh ? '角色' : 'Role';
  String get familyRoleMember => isZh ? '成员' : 'Member';
  String get familyRoleCoCurating => isZh ? '共同策展人' : 'Co-Curator';
  String get familyRoleViewer => isZh ? '访客' : 'Viewer';
  String get familyAdd => isZh ? '添加' : 'Add';
  String get familyJoin => isZh ? '加入家庭' : 'Join Family';
  String get familyJoinWithCode => isZh ? '输入邀请码' : 'Enter Invite Code';
  String get familyJoinHint => isZh ? '输入6位邀请码以加入当前家庭' : 'Enter the 6-digit invite code to join this family';
  String get familyJoinSuccess => isZh ? '已加入家庭' : 'Joined family';
  String get familyJoinFailed => isZh ? '邀请码无效' : 'Invalid invite code';
  String get familyCancel => isZh ? '取消' : 'Cancel';
  String get familyRemoveTitle => isZh ? '移除成员' : 'Remove Member';
  String familyRemoveConfirm(String name) =>
      isZh ? '确定移除 $name 吗？' : 'Remove $name from the family?';
  String get familyRemove => isZh ? '移除' : 'Remove';
  String role(String value) {
    switch (value) {
      case 'member':
      case '成员':
      case 'Member':
        return familyRoleMember;
      case 'co_curator':
      case 'co-curator':
      case '共同策展人':
      case 'Co-Curator':
        return familyRoleCoCurating;
      case 'viewer':
      case '访客':
      case 'Viewer':
        return familyRoleViewer;
      default:
        return value;
    }
  }

  // ── Login ───────────────────────────────────────────
  String get loginTitle => isZh ? '传世档案' : 'The Heirloom Archive';
  String get loginSubtitle =>
      isZh ? '家庭库存管理智能平台' : 'Family Inventory Management';
  String get loginPhone => isZh ? '手机号码' : 'Phone Number';
  String get loginPhoneHint => isZh ? '请输入手机号码' : 'Enter phone number';
  String get loginCode => isZh ? '验证码' : 'Verification Code';
  String get loginCodeHint => isZh ? '请输入6位验证码' : 'Enter 6-digit code';
  String get loginButton => isZh ? '登录' : 'Sign In';
  String get loginWeChat => isZh ? '微信登录' : 'Continue with WeChat';
  String get loginWeChatSyncHint =>
      isZh ? '登录后昵称与头像将同步自微信账号' : 'Your in-app name and avatar will sync from your WeChat account';
  String get loginUseBackup => isZh ? '使用手机号验证码登录' : 'Use phone verification code';
  String get loginHideBackup => isZh ? '收起备用登录' : 'Hide backup login';
  String get loginBackupAccount => isZh ? '备用登录' : 'Backup Login';
  String get loginAvatarManagedByWeChat =>
      isZh ? '头像与昵称由微信账号同步管理' : 'Avatar and display name are synced from your WeChat account';
  String get loginSendCode => isZh ? '发送验证码' : 'Send Code';
  String get loginCodeSent => isZh ? '验证码已发送' : 'Verification code sent';
  String get loginHelpAction => isZh ? '遇到问题？' : 'Need help?';
  String get loginPhoneRequired =>
      isZh ? '请输入手机号' : 'Please enter phone number';
  String get loginCodeRequired =>
      isZh ? '请输入验证码' : 'Please enter verification code';
  String get loginFailed =>
      isZh ? '登录失败，请重试' : 'Login failed, please try again';

  // ── Statistics ──────────────────────────────────────
  String get statsTitle => isZh ? '月度审计' : 'Monthly Audit';
  String get statsMonthlySpend => isZh ? '月度支出' : 'Monthly Spend';
  String get statsTotalItems => isZh ? '物品总数' : 'Total Items';
  String get statsWasteReduction => isZh ? '减少浪费' : 'Waste Reduction';
  String get statsMonthlyTrends => isZh ? '月度趋势' : 'Monthly Trends';
  String get statsCategoryUtilization =>
      isZh ? '分类利用率' : 'Category Utilization';
  String get statsFood => isZh ? '食品' : 'Food';
  String get statsMedicine => isZh ? '药品' : 'Medicine';
  String get statsHousehold => isZh ? '家居' : 'Household';
  String get statsEfficiencyLeakage => isZh ? '效率损失' : 'Efficiency Leakage';
  String get statsExpiredItems => isZh ? '过期物品' : 'Expired Items';
  String get statsMoneyLost => isZh ? '损失金额' : 'Money Lost';
  String get statsMonthlySpendValue => isZh ? '¥1,280' : '¥1,280';
  String get statsWasteReductionValue => '85%';
  String get statsMoneyLostValue => isZh ? '¥42.15' : r'$42.15';
  String get statsRecommendation => isZh ? '策展人建议' : "Curator's Recommendation";
  String get statsRecommendationText => isZh
      ? '根据您的库存模式，考虑将乳制品的最大库存减少 20%，以减少过期浪费。'
      : 'Based on your inventory patterns, consider reducing the max stock of Dairy items by 20% to minimize expiry waste.';

  // ── Nav Drawer ──────────────────────────────────────
  String get drawerProfile => isZh ? '个人档案' : 'Profile';
  String get drawerFamilyArchive => isZh ? '家族档案' : 'Family Archive';
  String get drawerExportData => isZh ? '导出数据' : 'Export Data';
  String get drawerBackupHistory => isZh ? '备份历史' : 'Backup History';
  String get drawerPreferences => isZh ? '应用偏好' : 'App Preferences';
  String get drawerHouseholdLedger =>
      isZh ? '家庭档案账本' : 'Vance Household Ledger';

  // ── Item Card ───────────────────────────────────────
  String get cardExpired => isZh ? '已过期' : 'EXPIRED';
  String get cardExpiresSoon => isZh ? '即将过期' : 'EXPIRES SOON';
  String get cardLowStock => isZh ? '库存不足' : 'LOW STOCK';
  String get cardHealthy => isZh ? '状态良好' : 'HEALTHY';
  String get cardAddedBy => isZh ? '添加者' : 'Added by';
  String get cardStock => isZh ? '库存' : 'Stock';
  String get cardExpires => isZh ? '过期' : 'Expires';
  String get cardPrice => isZh ? '价格' : 'Price';
  String get cardPerDay => isZh ? '/天' : '/day';
  String cardDaysOwned(int n) => isZh ? '持有$n天' : 'Owned $n days';
  String get cardPurchasePrice => isZh ? '购入' : 'Purchased at';
  String get cardNoPriceRecorded => isZh ? '未记录价格' : 'No price recorded';
  String get cardAddedToday => isZh ? '今日添加' : 'Added today';

  // ── Categories (used in filters) ────────────────────
  String category(String cat) {
    final sub = CategoryGroup.findByKey(cat);
    if (sub != null) return isZh ? sub.labelZh : sub.labelEn;
    // Fallback: check parent group key
    for (final g in categoryGroups) {
      if (g.key == cat) return isZh ? g.labelZh : g.labelEn;
    }
    // Old category fallback
    switch (cat) {
      case 'Food':
        return isZh ? '食品' : 'Food';
      case 'Drinks':
        return isZh ? '饮品' : 'Drinks';
      case 'Home':
        return isZh ? '家居' : 'Home';
      case 'Care':
        return isZh ? '个护' : 'Care';
      case 'Food_Staple':
        return isZh ? '主食' : 'Staple';
      case 'Food_Snack':
        return isZh ? '零食' : 'Snack';
      case 'Food_Seasoning':
        return isZh ? '调味品' : 'Seasoning';
      case 'Food_Canned':
        return isZh ? '罐头/速食' : 'Canned/Fast';
      case 'Food_Produce':
        return isZh ? '果蔬' : 'Produce';
      case 'Food_MeatDairy':
        return isZh ? '肉蛋奶' : 'Meat/Dairy';
      case 'Drink_Water':
        return isZh ? '饮用水' : 'Water';
      case 'Drink_TeaCoffee':
        return isZh ? '茶/咖啡' : 'Tea/Coffee';
      case 'Drink_Alcohol':
        return isZh ? '酒水' : 'Alcohol';
      case 'Drink_Juice':
        return isZh ? '果汁/饮料' : 'Juice/Drink';
      case 'Medicine_Drug':
        return isZh ? '药品' : 'Drug';
      case 'Medicine_Supplement':
        return isZh ? '保健品' : 'Supplement';
      case 'Medicine_FirstAid':
        return isZh ? '急救用品' : 'First Aid';
      case 'Home_Cleaning':
        return isZh ? '清洁用品' : 'Cleaning';
      case 'Home_Paper':
        return isZh ? '纸品/日用' : 'Paper/Daily';
      case 'Home_Tools':
        return isZh ? '工具/五金' : 'Tools';
      case 'Home_Kitchen':
        return isZh ? '厨房用品' : 'Kitchenware';
      case 'Home_Electronics':
        return isZh ? '家电/数码' : 'Electronics';
      case 'Home_Stationery':
        return isZh ? '文具/办公' : 'Stationery';
      case 'Home_Storage':
        return isZh ? '收纳/装饰' : 'Storage/Decor';
      case 'Pet_Food':
        return isZh ? '宠物食品' : 'Pet Food';
      case 'Pet_Supply':
        return isZh ? '宠物用品' : 'Pet Supply';
      case 'Care_Skincare':
        return isZh ? '护肤/彩妆' : 'Skincare';
      case 'Care_Wash':
        return isZh ? '洗护用品' : 'Wash';
      case 'Clothing_Garment':
        return isZh ? '衣物' : 'Garment';
      case 'Clothing_Shoes':
        return isZh ? '鞋靴/配饰' : 'Shoes/Accessories';
      case 'Dairy':
        return isZh ? '乳制品' : 'Dairy';
      case 'Medicine':
        return isZh ? '药品' : 'Medicine';
      case 'Household':
        return isZh ? '家居' : 'Household';
      case 'Pet':
        return isZh ? '宠物' : 'Pet';
      case 'Spices':
        return isZh ? '调味料' : 'Spices';
      case 'Beverages':
        return isZh ? '饮料' : 'Beverages';
      case 'Clothing':
        return isZh ? '衣物' : 'Clothing';
      case 'Cosmetics':
        return isZh ? '化妆品' : 'Cosmetics';
      default:
        return cat;
    }
  }

  // ── Locations ───────────────────────────────────────
  String unit(String value) {
    switch (value) {
      case 'units':
        return unitUnits;
      case 'jars':
        return unitJars;
      case 'bottles':
        return unitBottles;
      case 'packs':
        return unitPacks;
      case 'liters':
        return unitLiters;
      case 'kg':
        return unitKg;
      case 'tablets':
        return unitTablets;
      case 'bags':
        return unitBags;
      case 'boxes':
        return unitBoxes;
      case 'cans':
        return unitCans;
      default:
        return value;
    }
  }

  // ── Locations ───────────────────────────────────────
  String location(String loc) {
    switch (loc) {
      case 'Kitchen':
        return isZh ? '厨房' : 'Kitchen';
      case 'Pantry':
        return isZh ? '储藏室' : 'Pantry';
      case 'Refrigerator':
        return isZh ? '冰箱' : 'Refrigerator';
      case 'Freezer':
        return isZh ? '冷冻室' : 'Freezer';
      case 'Bathroom':
        return isZh ? '浴室' : 'Bathroom';
      case 'Medicine Cabinet':
        return isZh ? '药箱' : 'Medicine Cabinet';
      case 'Storage Room':
        return isZh ? '储物间' : 'Storage Room';
      case 'Garage':
        return isZh ? '车库' : 'Garage';
      case 'Bedroom':
        return isZh ? '卧室' : 'Bedroom';
      case 'Living Room':
        return isZh ? '客厅' : 'Living Room';
      default:
        return loc;
    }
  }

  // ── Status ──────────────────────────────────────────
  String status(String s) {
    switch (s) {
      case 'unopened':
        return isZh ? '未开封' : 'Unopened';
      case 'opened':
        return isZh ? '已开封' : 'Opened';
      case 'in_use':
        return isZh ? '使用中' : 'In Use';
      default:
        return s;
    }
  }

}
