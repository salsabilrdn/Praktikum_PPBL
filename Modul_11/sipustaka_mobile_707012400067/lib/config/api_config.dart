class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8001/api',
  );
  static const timeout = Duration(seconds: 12);
  static String normalizeBaseUrl(String value) =>
      value.replaceAll(r'\:', ':').trim().replaceFirst(RegExp(r'/+$'), '');
  static Uri uri(String path) => Uri.parse('${normalizeBaseUrl(baseUrl)}$path');
}
