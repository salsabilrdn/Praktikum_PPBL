import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile11/services/api_service.dart';

void main() {
  for (final address in [
    'http://192.168.20.34:8000/api',
    r'http\://192.168.20.34:8000/api',
  ]) {
    test('GET posts uses a valid HTTP URL for $address', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), 'http://192.168.20.34:8000/api/posts');
        return http.Response('[]', 200);
      });
      final api = ApiService(client: client, baseUrl: address);
      expect(await api.getPosts(), isEmpty);
      client.close();
    });
  }
}
