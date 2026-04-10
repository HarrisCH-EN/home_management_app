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
      name: json['name'] as String?,
      brand: json['brand'] as String?,
      category: _normalizeCategory(json['category'] as String?),
      quantity: json['quantity'] is int
          ? json['quantity'] as int?
          : int.tryParse('${json['quantity']}'),
      unit: json['unit'] as String?,
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
    );
  }

  static String? _normalizeCategory(String? cat) {
    if (cat == null) return null;
    final valid = CategoryGroup.allKeys;
    for (final c in valid) {
      if (c.toLowerCase() == cat.toLowerCase().trim()) return c;
    }
    return null;
  }

  @override
  String toString() =>
      'RecognizedItem(name=$name, brand=$brand, category=$category, qty=$quantity, unit=$unit, price=$price)';
}

class GlmVisionService {
  static final _dio = Dio();

  static Future<RecognizedItem?> recognize(String imagePath) async {
    if (!ApiConfig.isConfigured) return null;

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
                {'type': 'text', 'text': _buildPrompt(ScanMode.object)},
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

      final json = jsonDecode(content) as Map<String, dynamic>;
      return RecognizedItem.fromJson(json);
    } catch (_) {
      return null;
    }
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

      final json = jsonDecode(content) as Map<String, dynamic>;
      final items = json['items'] as List?;
      if (items == null) return [];

      return items
          .map((e) => RecognizedItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static String _buildPrompt(ScanMode mode) {
    switch (mode) {
      case ScanMode.object:
        return '请识别图片中所有物品，返回JSON格式：'
            '{"items":[{"name":"物品名称","brand":"品牌","category":"分类","quantity":数量,"unit":"单位","price":单价数字或null},...]}'
            '分类（必须使用以下20个子分类key之一）：'
            'Food_Staple, Food_Snack, Food_Seasoning, Food_Canned, Food_Produce, Food_MeatDairy, '
            'Drink_TeaCoffee, Drink_Alcohol, Drink_Juice, '
            'Medicine_Drug, Medicine_Supplement, Medicine_FirstAid, '
            'Home_Cleaning, Home_Paper, Home_Tools, '
            'Pet_Food, Pet_Supply, '
            'Care_Skincare, Care_Wash, '
            'Clothing_Garment, Clothing_Shoes'
            '单位：bottles, jars, packs, kg, liters, tablets, units, bags, boxes, cans, cups, tubes, pieces, pairs, loaves, rolls, bars'
            '如果有价格标签就提取价格，没有就设price为null。数量默认为1。不能确定的字段设为null。';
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
