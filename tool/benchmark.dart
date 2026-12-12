import 'package:fairu_sdk_dart/fairu_sdk_dart.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Future<void> main() async {
  final sdk = FairuSdk(
      config: FairuClientConfig(),
      httpClient: MockClient((_) async =>
          http.Response('{"data":{"fairuFile":{"id":"demo"}}}', 200)));
  const count = 5000;
  final timer = Stopwatch();
  for (int i = -500; i < count; i++) {
    if (i == 0) timer.start();
    final result = await sdk.api.execute('fairuFile', {'id': 'demo'});
    if (result['id'] != 'demo') throw StateError('Mock failed');
  }
  timer.stop();
  sdk.close();
  print(
      'fairuFile with mocked HTTP: ${timer.elapsedMicroseconds / count} us/request over $count samples');
}
