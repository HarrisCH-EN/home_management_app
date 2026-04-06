import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:home_management_app/core/config/api_config.dart';

class RecognizedItem {
  final String? name;
  final String? brand;
  final String? category;
  final int? quantity;
  final String? unit;

  const RecognizedItem({this.name, this.brand, this.category, this.quantity, this.unit});

  factory RecognizedItem.fromJson(Map<String, dynamic> json) {
    return RecognizedItem(
      name: json['name'] as String?,
      brand: json['brand'] as String?,
      category: _normalizeCategory(json['category'] as String?),
      quantity: json['quantity'] is int ? json['quantity'] as int? : int.tryParse('${json['quantity']}'),
      unit: json['unit'] as String?,
    );
  }

  static String? _normalizeCategory(String? cat) {
    if (cat == null) return null;
    const valid = ['Food', 'Dairy', 'Medicine', 'Household', 'Spices', 'Beverages', 'Clothing', 'Cosmetics', 'Pet'];
    for (final c in valid) {
      if (c.toLowerCase() == cat.toLowerCase().trim()) return c;
    }
    return null;
  }

  @override
  String toString() => 'RecognizedItem(name=$name, brand=$brand, category=$category, qty=$quantity, unit=$unit)';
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
                {
                  'type': 'text',
                  'text': _buildPrompt(),
                },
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

  static String _buildPrompt() {
    return '识别图片中的物品，返回JSON格式：'
        '{"name":"物品名称","brand":"品牌","category":"分类","quantity":数量,"unit":"单位"}'
        '分类：Food, Dairy, Medicine, Household, Spices, Beverages, Clothing, Cosmetics, Pet'
        '单位：bottles, jars, packs, kg, liters, tablets, units, bags, boxes, cans, cups, tubes, pieces, pairs, loaves, rolls, bars'
        '不能确定的字段设为null。';
  }
}