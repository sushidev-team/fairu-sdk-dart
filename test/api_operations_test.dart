import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:fairu_sdk_dart/fairu_sdk_dart.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  final fixtures =
      jsonDecode(File('test/fixtures.json').readAsStringSync()) as Map;
  final catalog = jsonDecode(File('operations.json').readAsStringSync()) as Map;
  test('discovery and invalid requests are local', () async {
    expect(ApiOperations.discover().every((op) => op.kind == 'query'), isTrue);
    expect(ApiOperations.discover(includeMutations: true).map((op) => op.field),
        orderedEquals(fixtures.keys));
    expect(ApiOperations.discover(term: 'FilesCursor').single.field,
        'fairuFilesCursor');
    final sdk = FairuSdk(
        config: FairuClientConfig(),
        httpClient: MockClient((_) async => fail('network')));
    for (final name in [
      'unknown',
      'fairuFile',
      'updateFairuVideoChannelRadio'
    ]) {
      await expectLater(sdk.api.execute(name), throwsArgumentError);
    }
    await expectLater(
        sdk.api.execute('fairuTenant', {'bogus': false}), throwsArgumentError);
  });
  for (final name in fixtures.keys) {
    test('mock $name', () async {
      final fixture = fixtures[name];
      int requests = 0;
      final sdk = FairuSdk(
          config: FairuClientConfig(
              url: 'https://example.test/graphql', token: 'mock'),
          httpClient: MockClient((request) async {
            requests++;
            expect(request.headers['authorization'], 'Bearer mock');
            final body = jsonDecode(request.body);
            expect(body['variables'], fixture['variables']);
            expect(body['query'], contains(catalog[name]['operationName']));
            expect(body['query'], contains(name));
            return http.Response(jsonEncode({'data': fixture['data']}), 200,
                headers: {'content-type': 'application/json'});
          }));
      expect(await sdk.api.execute(name, fixture['variables']),
          fixture['data'][name]);
      expect(requests, 1);
      sdk.close();
    });
  }
  test('rejects GraphQL errors', () async {
    final sdk = FairuSdk(
        config: FairuClientConfig(),
        httpClient: MockClient((_) async =>
            http.Response('{"errors":[{"message":"mock failure"}]}', 200)));
    await expectLater(
        sdk.api.execute('fairuTenant'), throwsA(isA<FairuError>()));
  });
  test('upload sends bytes to a separate client without GraphQL credentials',
      () async {
    final methods = <String>[];
    final sdk = FairuSdk(
        config: FairuClientConfig(token: 'mock'),
        httpClient: MockClient((_) async => http.Response(
            jsonEncode({
              'data': {
                '__typename': 'Mutation',
                'createFairuUploadLink': {
                  '__typename': 'FairuUploadLink',
                  'id': 'one',
                  'mime': 'image/png',
                  'upload_url': 'https://example.test/file',
                  'sync_url': 'https://example.test/sync'
                }
              }
            }),
            200)),
        uploadClient: MockClient((request) async {
          expect(request.headers.containsKey('authorization'), isFalse);
          methods.add(request.method);
          if (request.method == 'PUT') expect(request.bodyBytes, [1, 2, 3]);
          return http.Response('', 200);
        }));
    final result = await sdk.upload
        .simple(file: Uint8List.fromList([1, 2, 3]), filename: 'demo.png');
    expect(result.id, 'one');
    final folder = await Directory.systemTemp.createTemp('fairu-mock-');
    try {
      final image =
          await File('${folder.path}/demo.png').writeAsBytes([1, 2, 3]);
      await sdk.upload.simple(file: image, filename: 'demo.png');
    } finally {
      await folder.delete(recursive: true);
    }
    expect(methods, ['PUT', 'GET', 'PUT', 'GET']);
    sdk.close();
  });
}
