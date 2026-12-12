import 'package:fairu_sdk_dart/fairu_sdk_dart.dart';

Future<List<dynamic>> listFiles(Future<String?> Function() getToken) async {
  final sdk = FairuSdk(
      config: FairuClientConfig(
    url: 'https://api.fairu.app/graphql',
    getToken: getToken,
  ));
  try {
    final page = await sdk.api.execute('fairuFilesCursor', {'first': 25});
    return page?['data'] as List<dynamic>? ?? [];
  } finally {
    sdk.close();
  }
}
