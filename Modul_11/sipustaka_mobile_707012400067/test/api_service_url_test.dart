import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sipustaka_mobile_707012400067/services/api_service.dart';

void main() {
  for (final address in [
    'http://10.20.114.52:8001/api',
    r'http\://10.20.114.52:8001/api',
  ]) {
    test('books uses a valid URL for $address', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), 'http://10.20.114.52:8001/api/books');
        return http.Response('[]', 200);
      });
      final api = ApiService(client: client, baseUrl: address);
      expect(await api.books(), isEmpty);
      client.close();
    });
  }
}
