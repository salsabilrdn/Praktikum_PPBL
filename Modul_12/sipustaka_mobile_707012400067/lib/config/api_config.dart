class ApiConfig {
  // USB: adb reverse tcp:8014 tcp:8014; ganti lewat --dart-define=API_BASE_URL.
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8014/api',
  );
  static const timeout = Duration(seconds: 10);
  static String normalizeBaseUrl(String value) =>
      value.trim().replaceAll(r'\:', ':').replaceFirst(RegExp(r'/+$'), '');
  static Uri uri(String path) => Uri.parse('${normalizeBaseUrl(baseUrl)}$path');
}
