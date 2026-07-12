import 'package:home_management_app/core/config/api_key.dart';

class ApiConfig {
  ApiConfig._();

  static String get glmApiKey => ApiKey.glmApiKey;
  static const String glmBaseUrl = 'https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions';
  static const String glmModel = 'qwen-vl-max';

  static bool get isConfigured => glmApiKey != 'YOUR_GLM_API_KEY';
}
