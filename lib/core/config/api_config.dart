class ApiConfig {
  ApiConfig._();

  static const String glmApiKey = '7e17ffde848649418c48fe7be8691bc8.2XOMGjAJfd7q88ly';
  static const String glmBaseUrl = 'https://open.bigmodel.cn/api/paas/v4/chat/completions';
  static const String glmModel = 'glm-4.6v-flash';

  static bool get isConfigured => glmApiKey != 'YOUR_GLM_API_KEY';
}
