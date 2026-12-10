class ApiConfig {
  static const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.21.36.39:8000/api');
  static const timeout = Duration(seconds: 10);
  static Uri uri(String path) => Uri.parse('${baseUrl.replaceFirst(RegExp(r'/+$'), '')}$path');
}
