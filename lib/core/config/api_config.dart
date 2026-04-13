class ApiConfig {
  ApiConfig._();

  static const String glmApiKey = 'sk-f82d0f8cfc824858a71b2044c5a194f5';
  static const String glmBaseUrl = 'https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions';
  static const String glmModel = 'qwen-vl-max';

  static bool get isConfigured => glmApiKey != 'YOUR_GLM_API_KEY';
}


