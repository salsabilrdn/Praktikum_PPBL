/// Alamat Wi-Fi laptop untuk HP. Emulator dapat memakai API_BASE_URL sendiri.
class ApiConfig {
  static const String ip = '192.168.20.34';
  static const String port = '8000';
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.20.34:8000/api',
  );
}
