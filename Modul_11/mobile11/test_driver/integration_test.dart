import 'dart:io';
import 'dart:convert';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final out = Directory('docs/bukti')..createSync(recursive: true);
  await integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      File('${out.path}/$name.png').writeAsBytesSync(bytes);
      return true;
    },
    responseDataCallback: (data) async {
      File('${out.path}/integration-results.json')
          .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(data));
    },
    writeResponseOnFailure: true,
  );
}
