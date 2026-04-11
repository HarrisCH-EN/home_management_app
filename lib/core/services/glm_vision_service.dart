import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:home_management_app/core/config/api_config.dart';
import 'package:home_management_app/core/constants/app_constants.dart';

enum ScanMode { object, order, receipt }

class RecognizedItem {
  final String? name;
  final String? brand;
  final String? category;
  final int? quantity;
  final String? unit;
  final double? price;

  const RecognizedItem({
    this.name,
    this.brand,
    this.category,
    this.quantity,
    this.unit,
    this.price,
  });

  factory RecognizedItem.fromJson(Map<String, dynamic> json) {
    return RecognizedItem(
      name: _normalizeName(json['name']),
      brand: _normalizeBrand(json['brand']),
      category: _normalizeCategory(json['category']),
      quantity: _normalizeQuantity(json['quantity']),
      unit: _normalizeUnit(json['unit']),
      price: _normalizePrice(json['price']),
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
      if (group.labelZh == cat || group.labelEn.toLowerCase() == cat.toLowerCase()) {
        return group.children.first.key;
      }
      for (final child in group.children) {
        if (child.labelZh == cat || child.labelEn.toLowerCase() == cat.toLowerCase()) {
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

  @override
  String toString() =>
      'RecognizedItem(name=$name, brand=$brand, category=$category, qty=$quantity, unit=$unit, price=$price)';
}

class GlmVisionService {
  static final _dio = Dio();

  static Future<RecognizedItem?> recognize(String imagePath) async {
    final items = await recognizeMultiple(imagePath, mode: ScanMode.object);
    return items.isNotEmpty ? items.first : null;
  }

  static Future<List<RecognizedItem>> recognizeMultiple(
    String imagePath, {
    ScanMode mode = ScanMode.object,
  }) async {
    if (!ApiConfig.isConfigured) return [];

    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await _dio.post(
        ApiConfig.glmBaseUrl,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${ApiConfig.glmApiKey}',
          },
        ),
        data: {
          'model': ApiConfig.glmModel,
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'image_url',
                  'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
                },
                {'type': 'text', 'text': _buildPrompt(mode)},
              ],
            },
          ],
          'response_format': {'type': 'json_object'},
        },
      );

      if (response.statusCode != 200) return [];

      final data = response.data as Map<String, dynamic>;
      final choices = data['choices'] as List?;
      if (choices == null || choices.isEmpty) return [];

      final content = choices[0]['message']['content'] as String?;
      if (content == null) return [];

      final json = _extractJsonObject(content);
      final items = json['items'] as List?;
      if (items == null) return [];

      return items
          .whereType<Map<String, dynamic>>()
          .map(RecognizedItem.fromJson)
          .where((item) => item.name != null)
          .toList();
    } catch (_) {
      return [];
    }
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

  static String _buildPrompt(ScanMode mode) {
    switch (mode) {
      case ScanMode.object:
        return '请识别图片中所有物品，只返回JSON，不要返回解释文字。格式：'
            '{"items":[{"name":"物品名称或null","brand":"品牌或null","category":"分类key或null","quantity":数量或null,"unit":"单位或null","price":单价数字或null}]}'
            'category 只能从以下 key 中选择，否则填 null：${CategoryGroup.allKeys.join(', ')}。'
            'unit 只能从以下值中选择，否则填 null：${AppConstants.defaultUnits.join(', ')}。'
            '无法确定的字段必须填 null，不要猜测。'
            'quantity 只填数字，单个物品不确定时填 1。'
            '如果没有清晰价格标签，price 填 null。';
      case ScanMode.order:
        return '这是一张电商订单截图，请识别其中所有已购商品，返回JSON格式：'
            '{"items":[{"name":"商品名称","brand":"品牌或null","category":"分类或null","quantity":购买数量,"unit":"单位或null","price":单价},...]}'
            '只提取商品信息，忽略订单号、地址、运费、优惠等非商品内容。'
            '分类可使用：Food_Staple, Food_Snack, Food_Seasoning, Food_Canned, Food_Produce, Food_MeatDairy, Drink_TeaCoffee, Drink_Alcohol, Drink_Juice, Medicine_Drug, Medicine_Supplement, Medicine_FirstAid, Home_Cleaning, Home_Paper, Home_Tools, Pet_Food, Pet_Supply, Care_Skincare, Care_Wash, Clothing_Garment, Clothing_Shoes';
      case ScanMode.receipt:
        return '这是一张购物小票/收据，请识别其中所有商品，返回JSON格式：'
            '{"items":[{"name":"商品名称","brand":null,"category":null,"quantity":数量,"unit":null,"price":单价},...]}'
            '只提取商品信息，忽略小计/总计/税费/优惠/会员卡号等非商品内容。数量如果不确定就设为1。';
    }
  }
}
