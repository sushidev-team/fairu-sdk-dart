import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:fairu_sdk_dart/fairu_sdk_dart.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  final fixtures =
      jsonDecode(File('test/resource_fixtures.json').readAsStringSync()) as Map;
  FairuSdk clientFor(List<String> fields) {
    addTearDown(() => expect(fields, isEmpty));
    return FairuSdk(
        config: FairuClientConfig(url: 'https://example.test/graphql'),
        httpClient: MockClient((request) async {
          final body = jsonDecode(request.body);
          final field = fields.removeAt(0);
          expect(body['query'], contains(field));
          return http.Response(jsonEncode({'data': fixtures[field]}), 200,
              headers: {'content-type': 'application/json'});
        }),
        uploadClient: MockClient((request) async {
          expect(request.url.host, 'example.test');
          return http.Response('', 200, headers: {'etag': '"demo"'});
        }));
  }

  test("assets.find", () async {
    final sdk = clientFor(["fairuFile"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.find('demo'), isNotNull);
  });
  test("assets.findByPath", () async {
    final sdk = clientFor(["fairuFileByPath"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.findByPath('demo'), isNotNull);
  });
  test("assets.list", () async {
    final sdk = clientFor(["fairuFiles"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.list(), isA<PaginatedResult>());
  });
  test("assets.search", () async {
    final sdk = clientFor(["fairuSearch"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.search(searchTerm: 'demo'), isA<PaginatedResult>());
  });
  test("assets.findMany", () async {
    final sdk = clientFor(["fairuMultipleFiles"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.findMany(['demo']), isNotNull);
  });
  test("assets.getTotalSize", () async {
    final sdk = clientFor(["fairuFilesTotalSize"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.getTotalSize(['demo']), 4294967296);
  });
  test("assets.update", () async {
    final sdk = clientFor(["updateFairuFile"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.update(id: 'demo', name: 'demo'), isNotNull);
  });
  test("assets.delete", () async {
    final sdk = clientFor(["deleteFairuFile"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.delete('demo'), isTrue);
  });
  test("assets.block", () async {
    final sdk = clientFor(["blockFairuFile"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.block('demo'), isTrue);
  });
  test("assets.unblock", () async {
    final sdk = clientFor(["unblockFairuFile"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.unblock('demo'), isTrue);
  });
  test("assets.rename", () async {
    final sdk = clientFor(["renameFairuFile"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.rename('demo', 'new'), isNotNull);
  });
  test("assets.move", () async {
    final sdk = clientFor(["moveFairuFile"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.move('demo'), isTrue);
  });
  test("assets.duplicate", () async {
    final sdk = clientFor(["duplicateFairuFile"]);
    addTearDown(sdk.close);
    expect(await sdk.assets.duplicate('demo'), isTrue);
  });
  test("galleries.find", () async {
    final sdk = clientFor(["fairuGallery"]);
    addTearDown(sdk.close);
    expect(await sdk.galleries.find('demo'), isNotNull);
  });
  test("galleries.list", () async {
    final sdk = clientFor(["fairuGalleries"]);
    addTearDown(sdk.close);
    expect(
        await sdk.galleries.list(tenantIds: ['demo']), isA<PaginatedResult>());
  });
  test("galleries.create", () async {
    final sdk = clientFor(["createFairuGallery"]);
    addTearDown(sdk.close);
    expect(await sdk.galleries.create(name: 'demo'), isNotNull);
  });
  test("galleries.update", () async {
    final sdk = clientFor(["updateFairuGallery"]);
    addTearDown(sdk.close);
    expect(await sdk.galleries.update(id: 'demo', name: 'demo'), isNotNull);
  });
  test("galleries.delete", () async {
    final sdk = clientFor(["deleteFairuGallery"]);
    addTearDown(sdk.close);
    expect(await sdk.galleries.delete('demo'), isTrue);
  });
  test("galleries.createShareLink", () async {
    final sdk = clientFor(["createFairuGalleryShareLink"]);
    addTearDown(sdk.close);
    expect(await sdk.galleries.createShareLink('demo'), isNotNull);
  });
  test("copyrights.find", () async {
    final sdk = clientFor(["fairuCopyright"]);
    addTearDown(sdk.close);
    expect(await sdk.copyrights.find('demo'), isNotNull);
  });
  test("copyrights.list", () async {
    final sdk = clientFor(["fairuCopyrights"]);
    addTearDown(sdk.close);
    expect(await sdk.copyrights.list(), isA<PaginatedResult>());
  });
  test("copyrights.create", () async {
    final sdk = clientFor(["createFairuCopyright"]);
    addTearDown(sdk.close);
    expect(await sdk.copyrights.create(name: 'demo'), isNotNull);
  });
  test("copyrights.update", () async {
    final sdk = clientFor(["updateFairuCopyright"]);
    addTearDown(sdk.close);
    expect(await sdk.copyrights.update(id: 'demo', name: 'demo'), isNotNull);
  });
  test("copyrights.delete", () async {
    final sdk = clientFor(["deleteFairuCopyright"]);
    addTearDown(sdk.close);
    expect(await sdk.copyrights.delete('demo'), isTrue);
  });
  test("licenses.find", () async {
    final sdk = clientFor(["fairuLicense"]);
    addTearDown(sdk.close);
    expect(await sdk.licenses.find('demo'), isNotNull);
  });
  test("licenses.list", () async {
    final sdk = clientFor(["fairuLicenses"]);
    addTearDown(sdk.close);
    expect(await sdk.licenses.list(), isA<PaginatedResult>());
  });
  test("licenses.create", () async {
    final sdk = clientFor(["createFairuLicense"]);
    addTearDown(sdk.close);
    expect(await sdk.licenses.create(name: 'demo'), isNotNull);
  });
  test("licenses.update", () async {
    final sdk = clientFor(["updateFairuLicense"]);
    addTearDown(sdk.close);
    expect(await sdk.licenses.update(id: 'demo', name: 'demo'), isNotNull);
  });
  test("licenses.delete", () async {
    final sdk = clientFor(["deleteFairuLicense"]);
    addTearDown(sdk.close);
    expect(await sdk.licenses.delete('demo'), isTrue);
  });
  test("folders.getContent", () async {
    final sdk = clientFor(["fairuFolder"]);
    addTearDown(sdk.close);
    expect(await sdk.folders.getContent(), isA<PaginatedResult>());
  });
  test("folders.findByPath", () async {
    final sdk = clientFor(["fairuFolderByPath"]);
    addTearDown(sdk.close);
    expect(await sdk.folders.findByPath('demo'), isNotNull);
  });
  test("folders.create", () async {
    final sdk = clientFor(["createFairuFolder"]);
    addTearDown(sdk.close);
    expect(await sdk.folders.create(name: 'demo'), isNotNull);
  });
  test("folders.update", () async {
    final sdk = clientFor(["updateFairuFolder"]);
    addTearDown(sdk.close);
    expect(await sdk.folders.update(id: 'demo', name: 'demo'), isNotNull);
  });
  test("folders.delete", () async {
    final sdk = clientFor(["deleteFairuFolder"]);
    addTearDown(sdk.close);
    expect(await sdk.folders.delete('demo'), isTrue);
  });
  test("folders.rename", () async {
    final sdk = clientFor(["renameFairuFolder"]);
    addTearDown(sdk.close);
    expect(await sdk.folders.rename('demo', 'new'), isNotNull);
  });
  test("folders.move", () async {
    final sdk = clientFor(["moveFairuFolder"]);
    addTearDown(sdk.close);
    expect(await sdk.folders.move('demo'), isTrue);
  });
  test("tenant.get", () async {
    final sdk = clientFor(["fairuTenant"]);
    addTearDown(sdk.close);
    expect(await sdk.tenant.get(), isNotNull);
  });
  test("tenant.update", () async {
    final sdk = clientFor(["updateFairuTenant"]);
    addTearDown(sdk.close);
    expect(await sdk.tenant.update(name: 'demo'), isNotNull);
  });
  test("tenant.healthCheck", () async {
    final sdk = clientFor(["fairuHealthCheck"]);
    addTearDown(sdk.close);
    expect(await sdk.tenant.healthCheck(), isNotNull);
  });
  test("tenant.getSupportedDomains", () async {
    final sdk = clientFor(["fairuSupportedDomains"]);
    addTearDown(sdk.close);
    expect(await sdk.tenant.getSupportedDomains(), isNotNull);
  });
  test('multipart upload finishes and synchronizes', () async {
    final sdk = clientFor([
      'initFairuMultipartUpload',
      'getFairuMultipartPartUrl',
      'completeFairuMultipartUpload'
    ]);
    addTearDown(sdk.close);
    final session =
        await sdk.upload.initMultipart(filename: 'demo.png', fileSize: 1);
    final part = await session.getPartUrl(1);
    expect(await session.uploadPart(part, Uint8List.fromList([7])), 'demo');
    expect((await session.complete()).id, 'demo');
  });
  test('multipart abort prevents further writes', () async {
    final sdk =
        clientFor(['initFairuMultipartUpload', 'abortFairuMultipartUpload']);
    addTearDown(sdk.close);
    final session =
        await sdk.upload.initMultipart(filename: 'demo.png', fileSize: 1);
    expect(await session.abort(), isTrue);
    await expectLater(session.complete(), throwsA(isA<FairuError>()));
  });
}
