/// Official Dart/Flutter SDK for the Fairu Digital Asset Management API.
///
/// This library provides a type-safe client for interacting with the Fairu
/// GraphQL API, including:
/// - Asset management (files)
/// - Folder management
/// - Gallery management
/// - Copyright and license management
/// - File uploads (simple and multipart)
/// - FileProxy URL builder for image transformations
///
/// ## Quick Start
///
/// ```dart
/// import 'package:fairu_sdk_dart/fairu_sdk_dart.dart';
///
/// void main() async {
///   final fairu = FairuSdk(
///     config: FairuClientConfig(token: 'your-api-token'),
///   );
///
///   // Fetch an asset
///   final asset = await fairu.assets.find('asset-id');
///   print('Asset: ${asset?['name']}');
///
///   // List assets
///   final assets = await fairu.assets.list(page: 1, perPage: 10);
///   print('Total assets: ${assets.paginatorInfo.total}');
///
///   // Build FileProxy URL
///   final url = fileProxy('asset-id', 'image.jpg')
///     .width(800)
///     .height(600)
///     .format(ImageFormat.webp)
///     .build();
///   print('Image URL: $url');
/// }
/// ```
library fairu_sdk_dart;

export 'src/fairu_sdk.dart';
