import 'package:home_management_app/core/config/api_key.dart';

class ApiConfig {
  ApiConfig._();

  static String get qwenApiKey => ApiKey.qwenApiKey;
  static const String qwenBaseUrl =
      'https://ws-htdg4tl0n1drlats.cn-beijing.maas.aliyuncs.com/compatible-mode/v1/chat/completions';
  static const String qwenModel = 'qwen3.7-plus';

  static bool get isConfigured => qwenApiKey != 'YOUR_QWEN_API_KEY';
}
