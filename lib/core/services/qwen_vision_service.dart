import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:home_management_app/core/config/api_config.dart';
import 'package:home_management_app/core/constants/app_constants.dart';

enum ScanMode { object, order, receipt, label }

class NormalizedCropBox {
  final double x;
  final double y;
  final double width;
  final double height;

  const NormalizedCropBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  factory NormalizedCropBox.fromJson(Map<String, dynamic> json) {
    final x = _normalizeCoordinate(json['x']);
    final y = _normalizeCoordinate(json['y']);
    final width = _normalizeCoordinate(json['width']);
    final height = _normalizeCoordinate(json['height']);
    if (x == null || y == null || width == null || height == null) {
      throw const FormatException('Invalid crop box');
    }
    if (width <= 0 || height <= 0 || x >= 1 || y >= 1) {
      throw const FormatException('Invalid crop box');
    }
    final clampedX = x.clamp(0.0, 1.0);
    final clampedY = y.clamp(0.0, 1.0);
    final maxWidth = 1.0 - clampedX;
    final maxHeight = 1.0 - clampedY;
    final clampedWidth = width.clamp(0.0, maxWidth);
    final clampedHeight = height.clamp(0.0, maxHeight);
    if (clampedWidth <= 0 || clampedHeight <= 0) {
      throw const FormatException('Invalid crop box');
    }
    return NormalizedCropBox(
      x: clampedX,
      y: clampedY,
      width: clampedWidth,
      height: clampedHeight,
    );
  }

  static double? _normalizeCoordinate(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().trim());
  }

  @override
  String toString() =>
      'NormalizedCropBox(x=$x, y=$y, width=$width, height=$height)';
}

class RecognizedItem {
  final String? name;
  final String? brand;
  final String? category;
  final int? quantity;
  final String? unit;
  final double? price;
  final NormalizedCropBox? cropBox;

  const RecognizedItem({
    this.name,
    this.brand,
    this.category,
    this.quantity,
    this.unit,
    this.price,
    this.cropBox,
  });

  RecognizedItem copyWith({
    String? name,
    String? brand,
    String? category,
    int? quantity,
    String? unit,
    double? price,
    NormalizedCropBox? cropBox,
    bool clearCropBox = false,
  }) {
    return RecognizedItem(
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      cropBox: clearCropBox ? null : (cropBox ?? this.cropBox),
    );
  }

  factory RecognizedItem.fromJson(Map<String, dynamic> json) {
    return RecognizedItem(
      name: _normalizeName(json['name']),
      brand: _normalizeBrand(json['brand']),
      category: _normalizeCategory(json['category']),
      quantity: _normalizeQuantity(json['quantity']),
      unit: _normalizeUnit(json['unit']),
      price: _normalizePrice(json['price']),
      cropBox: _normalizeCropBox(json['cropBox']),
    );
  }

  static String? _normalizeName(dynamic raw) {
    if (raw == null) return null;
    final value = raw.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
    if (value.isEmpty || value == 'null') return null;
    final cleaned = value.replaceAll(RegExp(r'^[xX]\d+\s*'), '');
    return cleaned.isEmpty ? null : cleaned;
  }

  static String? _normalizeBrand(dynamic raw) {
    if (raw == null) return null;
    final value = raw.toString().trim();
    if (value.isEmpty) return null;
    const invalid = {'null', 'unknown', 'n/a', '无'};
    return invalid.contains(value.toLowerCase()) ? null : value;
  }

  static String? _normalizeCategory(dynamic raw) {
    if (raw == null) return null;
    final cat = raw.toString().trim();
    if (cat.isEmpty) return null;
    final valid = CategoryGroup.allKeys;
    for (final c in valid) {
      if (c.toLowerCase() == cat.toLowerCase()) return c;
    }
    for (final group in categoryGroups) {
      if (group.labelZh == cat ||
          group.labelEn.toLowerCase() == cat.toLowerCase()) {
        return group.children.first.key;
      }
      for (final child in group.children) {
        if (child.labelZh == cat ||
            child.labelEn.toLowerCase() == cat.toLowerCase()) {
          return child.key;
        }
      }
    }
    return null;
  }

  static int? _normalizeQuantity(dynamic raw) {
    if (raw == null) return null;
    if (raw is int) return raw > 0 ? raw : null;
    if (raw is double) return raw > 0 ? raw.round() : null;
    final match = RegExp(r'\d+').firstMatch(raw.toString());
    if (match == null) return null;
    final value = int.tryParse(match.group(0)!);
    return value != null && value > 0 ? value : null;
  }

  static String? _normalizeUnit(dynamic raw) {
    if (raw == null) return null;
    final value = raw.toString().trim().toLowerCase();
    if (value.isEmpty || value == 'null') return null;
    const aliases = {
      'unit': 'units',
      'piece': 'units',
      'pieces': 'units',
      'pcs': 'units',
      'jar': 'jars',
      'bottle': 'bottles',
      'pack': 'packs',
      'liter': 'liters',
      'l': 'liters',
      'bag': 'bags',
      'box': 'boxes',
      'can': 'cans',
      'tablet': 'tablets',
    };
    final normalized = aliases[value] ?? value;
    return AppConstants.defaultUnits.contains(normalized) ? normalized : null;
  }

  static double? _normalizePrice(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    final cleaned = raw.toString().replaceAll(RegExp(r'[^\d\.]'), '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  static NormalizedCropBox? _normalizeCropBox(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    try {
      return NormalizedCropBox.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  String toString() =>
      'RecognizedItem(name=$name, brand=$brand, category=$category, qty=$quantity, unit=$unit, price=$price, cropBox=$cropBox)';
}

class LabelInfo {
  final DateTime? produceDate;
  final DateTime? expireDate;
  final String? shelfLifeText;
  final String? ingredientsRawText;
  final String? allergensRawText;
  final String? origin;
  final String? notes;

  const LabelInfo({
    this.produceDate,
    this.expireDate,
    this.shelfLifeText,
    this.ingredientsRawText,
    this.allergensRawText,
    this.origin,
    this.notes,
  });

  bool get isEmpty =>
      produceDate == null &&
      expireDate == null &&
      shelfLifeText == null &&
      ingredientsRawText == null &&
      allergensRawText == null &&
      origin == null &&
      notes == null;

  factory LabelInfo.fromJson(Map<String, dynamic> json) {
    return LabelInfo(
      produceDate: _parseDate(json['produceDate'] ?? json['produce_date']),
      expireDate: _parseDate(json['expireDate'] ?? json['expire_date']),
      shelfLifeText: _normalizeText(
        json['shelfLifeText'] ?? json['shelf_life_text'],
      ),
      ingredientsRawText: _normalizeText(
        json['ingredientsRawText'] ?? json['ingredients_raw_text'],
      ),
      allergensRawText: _normalizeText(
        json['allergensRawText'] ?? json['allergens_raw_text'],
      ),
      origin: _normalizeText(json['origin']),
      notes: _normalizeText(json['notes']),
    );
  }

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    final value = raw.toString().trim();
    if (value.isEmpty || value == 'null') return null;
    return DateTime.tryParse(value);
  }

  static String? _normalizeText(dynamic raw) {
    if (raw == null) return null;
    final value = raw.toString().trim();
    if (value.isEmpty ||
        value == 'null' ||
        value == 'unknown' ||
        value == 'n/a' ||
        value == '\u65e0' ||
        value == '\u672a\u77e5') {
      return null;
    }
    return value;
  }
}

/// Thrown when API key is not configured.
class ApiNotConfiguredException implements Exception {
  @override
  String toString() => 'API key not configured';
}

/// Thrown on network/server errors.
class VisionNetworkException implements Exception {
  final String message;
  const VisionNetworkException(this.message);
  @override
  String toString() => 'Network error: $message';
}

/// Thrown when the cloud vision provider rejects the request.
class VisionAccessDeniedException implements Exception {
  const VisionAccessDeniedException(this.statusCode, {this.message});

  final int statusCode;
  final String? message;

  @override
  String toString() => message == null || message!.isEmpty
      ? 'Cloud recognition access denied (HTTP $statusCode)'
      : 'Cloud recognition access denied (HTTP $statusCode): $message';
}

/// Thrown when the model returns no items.
class EmptyResultException implements Exception {
  @override
  String toString() => 'No items recognized';
}

class QwenVisionService {
  static final _dio = Dio();

  static String get labelPromptForTesting => _buildPrompt(ScanMode.label);
  static String get receiptPromptForTesting => _buildPrompt(ScanMode.receipt);

  static Future<Map<String, dynamic>?> _callApi(
    String imagePath,
    String prompt,
  ) async {
    if (!ApiConfig.isConfigured) throw ApiNotConfiguredException();

    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await _dio.post(
        ApiConfig.qwenBaseUrl,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${ApiConfig.qwenApiKey}',
          },
        ),
        data: {
          'model': ApiConfig.qwenModel,
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'image_url',
                  'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
                },
                {'type': 'text', 'text': prompt},
              ],
            },
          ],
          'response_format': {'type': 'json_object'},
        },
      );

      if (response.statusCode != 200) return null;

      final data = response.data as Map<String, dynamic>;
      final choices = data['choices'] as List?;
      if (choices == null || choices.isEmpty) return null;

      final content = choices[0]['message']['content'] as String?;
      if (content == null) return null;

      return _extractJsonObject(content);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 401 || statusCode == 403) {
        throw VisionAccessDeniedException(
          statusCode!,
          message: _extractErrorMessage(e.response?.data),
        );
      }
      throw VisionNetworkException(_describeNetworkFailure(e));
    }
  }

  static String _describeNetworkFailure(DioException error) {
    final statusCode = error.response?.statusCode;
    if (statusCode != null) {
      return 'Cloud recognition request failed (HTTP $statusCode)';
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out';
      case DioExceptionType.connectionError:
        return 'Unable to reach the cloud recognition service';
      case DioExceptionType.cancel:
        return 'Cloud recognition request was cancelled';
      case DioExceptionType.badCertificate:
        return 'Cloud recognition certificate validation failed';
      case DioExceptionType.unknown:
      case DioExceptionType.badResponse:
        return error.message ?? 'Connection failed';
    }
  }

  static String? _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final directMessage = data['message'];
      if (directMessage is String && directMessage.trim().isNotEmpty) {
        return directMessage.trim();
      }

      final error = data['error'];
      if (error is Map<String, dynamic>) {
        final nestedMessage = error['message'];
        if (nestedMessage is String && nestedMessage.trim().isNotEmpty) {
          return nestedMessage.trim();
        }
      }
    }

    return null;
  }

  static Future<RecognizedItem?> recognize(String imagePath) async {
    final items = await recognizeMultiple(imagePath, mode: ScanMode.object);
    return items.isNotEmpty ? items.first : null;
  }

  static Future<List<RecognizedItem>> recognizeMultiple(
    String imagePath, {
    ScanMode mode = ScanMode.object,
  }) async {
    if (mode == ScanMode.order) {
      return _recognizeOrderByProductImages(imagePath);
    }

    final json = await _callApi(imagePath, _buildPrompt(mode));
    if (json == null) throw EmptyResultException();

    final items = json['items'] as List?;
    if (items == null || items.isEmpty) throw EmptyResultException();

    var result = items
        .whereType<Map<String, dynamic>>()
        .map(RecognizedItem.fromJson)
        .where((item) => item.name != null)
        .toList();

    if (result.isEmpty) throw EmptyResultException();
    if (mode == ScanMode.object && result.any((item) => item.cropBox == null)) {
      try {
        result = await _fillMissingCropBoxes(imagePath, result, mode: mode);
      } catch (_) {
        // Step 2 失败不阻塞识别结果，让用户手动裁切
      }
    }
    return result;
  }

  /// 订单截图识别——遵循语义实例检测流程：
  /// Step 1（文字识别）：纯文字识别，提取所有已购商品的结构化信息。AI 对文字识别很强。
  /// Step 2（语义实例检测）：把 Step 1 得到的每个商品名作为 cross-modal attention anchor，
  ///   让 AI 对"这个具体商品的缩略图"做 bounding box regression。单一目标锚定比泛泛寻找
  ///   缩略图稳定得多。
  static Future<List<RecognizedItem>> _recognizeOrderByProductImages(
    String imagePath,
  ) async {
    final products = await _recognizeOrderProductTextInfo(imagePath);
    if (products.isEmpty) throw EmptyResultException();

    List<NormalizedCropBox?> boxes;
    try {
      boxes = await _detectThumbnailsByProductNames(
        imagePath,
        products.map((p) => p.name ?? '').toList(),
      );
    } catch (_) {
      boxes = List.filled(products.length, null);
    }

    return [
      for (var i = 0; i < products.length; i++)
        products[i].copyWith(
          cropBox: i < boxes.length ? boxes[i] : null,
          clearCropBox: i >= boxes.length || boxes[i] == null,
        ),
    ];
  }

  static Future<List<RecognizedItem>> _recognizeOrderProductTextInfo(
    String imagePath,
  ) async {
    final json = await _callApi(imagePath, _buildOrderTextRecognitionPrompt());
    if (json == null) return const [];

    final items = json['items'] as List?;
    if (items == null || items.isEmpty) return const [];

    return items
        .whereType<Map<String, dynamic>>()
        .map(RecognizedItem.fromJson)
        .where((item) => item.name != null)
        .toList();
  }

  /// 对每个已识别商品名执行语义实例检测，返回与输入同长度、按序对应的 cropBox 列表。
  /// 任一商品无法定位时对应位置为 null。
  static Future<List<NormalizedCropBox?>> _detectThumbnailsByProductNames(
    String imagePath,
    List<String> names,
  ) async {
    if (names.isEmpty) return const [];

    final json = await _callApi(
      imagePath,
      _buildSemanticInstanceDetectionPrompt(names),
    );
    if (json == null) return List.filled(names.length, null);

    final items = (json['items'] as List?) ?? const [];
    final result = <NormalizedCropBox?>[];
    for (var i = 0; i < names.length; i++) {
      NormalizedCropBox? box;
      if (i < items.length) {
        final raw = items[i];
        if (raw is Map<String, dynamic>) {
          final cropRaw = raw['cropBox'];
          if (cropRaw is Map<String, dynamic>) {
            try {
              final parsed = NormalizedCropBox.fromJson(cropRaw);
              final squeezed = _squeezeToLeftSquare(parsed);
              if (_isValidOrderCropBox(squeezed)) box = squeezed;
            } catch (_) {
              box = null;
            }
          }
        }
      }
      result.add(box);
    }
    return result;
  }

  /// AI 经常把整行（缩略图+文字）框起来。把这种框压缩成合适大小的正方形，
  /// 并按照订单截图的布局规律调整位置：
  /// · X：左对齐（缩略图在行的最左侧），AI 给的 x 不靠谱时 fallback 到 0.04
  /// · Y：以原 box 的垂直中心为中心（缩略图在行里是垂直居中的）
  /// · 边长：取 min(w, h)，但强制落在 [0.06, 0.18] 范围内——这是订单截图缩略图
  ///   的典型尺寸范围；太大会把文字框进来，太小会糊掉。
  static NormalizedCropBox _squeezeToLeftSquare(NormalizedCropBox box) {
    const maxSide = 0.18;
    const minSide = 0.06;

    final rawSide = box.width < box.height ? box.width : box.height;
    var side = rawSide;
    if (side > maxSide) side = maxSide;
    if (side < minSide) side = minSide;

    var x = box.x > 0.20 ? 0.04 : box.x;
    final originalCenterY = box.y + box.height / 2;
    var y = originalCenterY - side / 2;

    if (x + side > 1.0) x = 1.0 - side;
    if (x < 0) x = 0;
    if (y + side > 1.0) y = 1.0 - side;
    if (y < 0) y = 0;

    return NormalizedCropBox(x: x, y: y, width: side, height: side);
  }

  static bool _isValidOrderCropBox(NormalizedCropBox box) {
    final area = box.width * box.height;
    if (area < 0.003 || area > 0.04) return false;
    if (box.x > 0.25) return false;
    if (box.width > 0.2 || box.height > 0.2) return false;
    return true;
  }

  static Future<List<RecognizedItem>> _fillMissingCropBoxes(
    String imagePath,
    List<RecognizedItem> items, {
    required ScanMode mode,
    List<String>? fallbackNames,
  }) async {
    final names =
        fallbackNames ??
        items
            .where((item) => item.cropBox == null && item.name != null)
            .map((item) => item.name!)
            .toList();
    if (names.isEmpty) return items;

    final json = await _callApi(imagePath, _buildCropPrompt(mode, names));
    if (json == null) return items;

    final cropItems =
        (json['items'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(RecognizedItem.fromJson)
            .where((item) => item.name != null && item.cropBox != null)
            .toList() ??
        const <RecognizedItem>[];
    if (cropItems.isEmpty) return items;

    final remaining = [...cropItems];
    return [
      for (final item in items)
        if (item.cropBox != null || item.name == null)
          item
        else
          (() {
            final index = remaining.indexWhere(
              (candidate) => candidate.name == item.name,
            );
            if (index == -1) return item;
            final match = remaining.removeAt(index);
            return item.copyWith(cropBox: match.cropBox);
          })(),
    ];
  }

  static Future<LabelInfo> recognizeLabel(String imagePath) async {
    final json = await _callApi(imagePath, _buildPrompt(ScanMode.label));
    if (json == null) return const LabelInfo();
    return LabelInfo.fromJson(json);
  }

  static Map<String, dynamic> _extractJsonObject(String content) {
    final trimmed = content.trim();
    try {
      return jsonDecode(trimmed) as Map<String, dynamic>;
    } catch (_) {
      final match = RegExp(r'\{[\s\S]*\}').firstMatch(trimmed);
      if (match == null) return const {};
      try {
        return jsonDecode(match.group(0)!) as Map<String, dynamic>;
      } catch (_) {
        return const {};
      }
    }
  }

  static String _buildCropPrompt(ScanMode mode, List<String> itemNames) {
    final itemList = itemNames.map((name) => '"$name"').join(', ');
    switch (mode) {
      case ScanMode.object:
        return '请只为以下已识别物品补充 cropBox，不要重新识别其他物品：[$itemList]。'
            '返回 JSON 格式：{"items":[{"name":"物品名称","cropBox":{"x":0到1之间的小数,"y":0到1之间的小数,"width":0到1之间的小数,"height":0到1之间的小数}或null}]}'
            'cropBox 必须完整包裹物体的全部轮廓（含顶部、底部、两侧边缘），宁可稍大也不要切掉物体的任何部分，但不要框整张图。'
            '如果同名物品出现多次，请按图中从左到右、从上到下顺序分别返回多条。'
            '如果看不到明确物体边界，cropBox 填 null。';
      case ScanMode.order:
        return '这是一张电商订单截图。下面这些商品名称已经识别完成：[$itemList]。\n'
            '你现在唯一的任务：为列表里每一个商品返回它在截图中的"商品主图"cropBox。\n'
            '返回 JSON：{"items":[{"name":"商品名称","cropBox":{"x":0.xxx,"y":0.xxx,"width":0.xxx,"height":0.xxx}或null}]}\n'
            '坐标是相对于整张原图的归一化小数，保留 3 位，x/y 为左上角。\n'
            '【订单截图布局提示】\n'
            '· 商品主图在该商品行最左侧，呈正方形小图；\n'
            '· 商品主图横向通常落在 x ∈ [0.02, 0.32] 之间；\n'
            '· 单张商品主图面积通常占整图 2%~10%；\n'
            '· 相邻商品按从上到下排列，y 坐标依次递增。\n'
            '【禁止行为】\n'
            '· 禁止返回覆盖整行（图+文字）的大框；\n'
            '· 禁止多个商品共用一个框；\n'
            '· 禁止返回店铺 logo、订单号、实付款、运费、优惠券、地址、配送信息的区域；\n'
            '· 禁止返回 width 或 height 大于 0.35 的框。\n'
            '只要框的中心落在商品图上、尺寸大致覆盖商品图即可（本地会自动修正为正方形）。\n'
            '如果某个商品确实无法定位主图，"cropBox" 字段必须显式返回 null，不要省略字段，也不要编造坐标。';
      case ScanMode.receipt:
      case ScanMode.label:
        return '';
    }
  }

  static String _buildOrderTextRecognitionPrompt() {
    return '这是一张电商订单截图（淘宝、京东、拼多多、美团、抖音等）。\n'
        '任务：仅执行文字识别（OCR）与商品信息结构化，不需要定位图像。\n\n'
        '返回 JSON：{"items":[{"name":"商品全称","brand":"品牌或null","category":"分类key或null","quantity":数量,"unit":"单位或null","price":单价或null},...]}\n\n'
        '· 按截图从上到下顺序输出；\n'
        '· name 必须保留规格、颜色、容量、口味、型号、款式等关键特征（如"蒙牛纯牛奶 250ml 24盒"而不是"牛奶"；"Nike 黑色休闲裤 L 码"而不是"裤子"）。这非常重要，因为下一步会根据这个 name 做视觉定位；\n'
        '· category 只能从以下 key 中选择，否则 null：${CategoryGroup.allKeys.join(', ')}；\n'
        '· unit 只能从以下值中选择，否则 null：${AppConstants.defaultUnits.join(', ')}；\n'
        '· price 不确定填 null；quantity 无法确定填 1；\n'
        '· 忽略店铺名、店铺 logo、订单号、下单时间、收货地址、运费、实付款、优惠券、满减、红包、积分、配送员、售后/评价按钮、推荐商品栏等所有非已购商品的文字。';
  }

  static String _buildSemanticInstanceDetectionPrompt(List<String> names) {
    final numberedList = [
      for (var i = 0; i < names.length; i++) '${i + 1}. "${names[i]}"',
    ].join('\n');

    return '你将在这张电商订单截图上执行【语义实例级目标检测 · Semantic Instance Detection】。\n\n'
        '目标商品列表（已由 OCR 识别完成，按截图从上到下顺序）：\n'
        '$numberedList\n\n'
        '对列表中的每一个目标商品，独立执行以下计算机视觉流程：\n\n'
        '【步骤 1 · 前景-背景语义区分 Foreground-Background Segmentation】\n'
        '屏蔽所有冗余干扰元素：顶部搜索栏、状态栏、店铺 logo/头像、订单号、下单时间、收货地址、价格/数量文字、优惠券、满减红包、底部导航栏、推荐商品栏、评价/售后按钮、二维码等。\n\n'
        '【步骤 2 · 跨模态注意力匹配 Cross-Modal Cross-Attention】\n'
        '将目标商品名作为文本 embedding，对截图执行跨模态交叉注意力：\n'
        '· 正向激活：对该目标商品的"缩略图像素区域"（实物照片，不是文字！）分配最高注意力权重；\n'
        '· 隐式抑制：降低其它商品缩略图、所有文字区域、UI 控件的注意力权重。\n\n'
        '【步骤 3 · 边界框回归 Bounding Box Regression】\n'
        '计算该缩略图像素的最小外接矩形 (Minimum Bounding Rectangle) 归一化坐标 (x, y, width, height)，x/y 为矩形左上角。\n\n'
        '【步骤 4 · 几何约束检验 Geometric Constraints】\n'
        '· 近似正方形：|width - height| < 0.02；\n'
        '· 尺寸合理：width、height 均 ∈ [0.08, 0.18]；\n'
        '· 空间位置：x ∈ [0.00, 0.10]（缩略图位于商品行最左侧）；\n'
        '· 纯净边界：右边界 (x + width) 绝不越过缩略图右缘进入文字区域；若 width > 0.2 则说明你越界了，必须回到步骤 3 重算。\n\n'
        '返回 JSON，items 数量必须与目标列表完全一致（${names.length} 条），按输入顺序一一对应：\n'
        '{"items":[{"name":"商品名","cropBox":{"x":0.xxx,"y":0.xxx,"width":0.xxx,"height":0.xxx}或null},...]}\n\n'
        '· 所有坐标归一化到 [0, 1]，保留 3 位小数；\n'
        '· 如果某个目标商品的缩略图在截图中无法准确定位（例如被遮挡、裁掉、或不可见），cropBox 必须显式返回 null。禁止编造坐标，禁止省略字段，禁止跳过条目。';
  }

  static String _buildPrompt(ScanMode mode) {
    switch (mode) {
      case ScanMode.object:
        return '请识别图片中所有物品，只返回JSON，不要返回解释文字。格式：'
            '{"items":[{"name":"物品名称或null","brand":"品牌或null","category":"分类key或null","quantity":数量或null,"unit":"单位或null","price":单价数字或null,"cropBox":{"x":0到1之间的小数,"y":0到1之间的小数,"width":0到1之间的小数,"height":0到1之间的小数}或null}]}'
            '重要：name 必须包含能区分同类物品的关键特征，如颜色、规格、型号、口味等。'
            '例如："粉色荧光笔"而不是"荧光笔"，"红色签字笔 0.5mm"而不是"签字笔"，"原味酸奶 200ml"而不是"酸奶"。'
            '如果同一图片中有多个相似但不同的物品（如不同颜色），必须在名称中体现差异。'
            'category 只能从以下 key 中选择，否则填 null：${CategoryGroup.allKeys.join(', ')}。'
            'unit 只能从以下值中选择，否则填 null：${AppConstants.defaultUnits.join(', ')}。'
            '无法确定的字段必须填 null，不要猜测。'
            'quantity 只填数字，单个物品不确定时填 1。'
            '如果没有清晰价格标签，price 填 null。'
            'cropBox 必须完整包裹物体的全部轮廓（含顶部、底部、两侧边缘），宁可稍大也不要切掉物体的任何部分，但不要框整张图或大片背景。'
            '坐标必须基于整张原图归一化到 0 到 1 之间。'
            '如果看不到明确物体边界，cropBox 填 null。';
      case ScanMode.order:
        return '';
      case ScanMode.receipt:
        return 'This is a shopping receipt. Recognize every purchased product and return JSON only in this format:'
            '{"items":[{"name":"product name","brand":"brand or null","category":"category key or null","quantity":1,"unit":"unit or null","price":0.0}]}'
            'Infer category from each product name whenever possible. Food, drinks, medicine, and supplements must not use a null category because they require mandatory production and expiry dates in the next stage.'
            'category must be one of these keys, otherwise null: ${CategoryGroup.allKeys.join(', ')}.'
            'unit must be one of these values, otherwise null: ${AppConstants.defaultUnits.join(', ')}.'
            'Ignore subtotal, total, tax, discounts, membership numbers, timestamps, and all other non-product lines. Use quantity 1 when uncertain.';
      case ScanMode.label:
        return 'Recognize the product label information in the image. Return JSON only with no explanation. Format:'
            '{"produceDate":"YYYY-MM-DD or null","expireDate":"YYYY-MM-DD or null","shelfLifeText":"raw shelf-life text or null","ingredientsRawText":"raw ingredients text or null","allergensRawText":"raw allergens text or null","origin":"origin or null","notes":"other important notes or null"}'
            'Focus on production date, shelf life or expiry date, ingredients, allergens, and origin.'
            'If the label has a production date plus shelf-life text such as 12 months, keep shelfLifeText and calculate expireDate.'
            'If the label also shows an explicitly printed expiry date, use that explicit expiry date in expireDate instead of the derived one.'
            'Only fill allergensRawText when allergens are explicitly stated on the label; otherwise return null.'
            'Dates must use YYYY-MM-DD format.'
            'Use null for anything uncertain.';
    }
  }
}
