import 'client/fairu_client.dart';
import 'client/config.dart';
import 'operations/asset_operations.dart';
import 'operations/folder_operations.dart';
import 'operations/gallery_operations.dart';
import 'operations/copyright_operations.dart';
import 'operations/license_operations.dart';
import 'operations/tenant_operations.dart';
import 'upload/upload_operations.dart';

export 'client/config.dart';
export 'client/fairu_client.dart';
export 'errors/fairu_error.dart';
export 'models/paginator_info.dart';
export 'operations/asset_operations.dart';
export 'operations/folder_operations.dart';
export 'operations/gallery_operations.dart';
export 'operations/copyright_operations.dart';
export 'operations/license_operations.dart';
export 'operations/tenant_operations.dart';
export 'fileproxy/file_proxy_builder.dart';
export 'upload/upload_operations.dart';

/// Main Fairu SDK class that provides access to all operations.
///
/// Example:
/// ```dart
/// final fairu = FairuSdk(
///   config: FairuClientConfig(token: 'your-api-token'),
/// );
///
/// // Assets
/// final asset = await fairu.assets.find('asset-id');
/// final assets = await fairu.assets.list(page: 1, perPage: 20);
///
/// // Folders
/// final folder = await fairu.folders.findByPath('/marketing/images');
///
/// // Upload
/// final result = await fairu.upload.simple(
///   file: file,
///   filename: 'image.jpg',
///   folderId: 'folder-id',
/// );
///
/// // FileProxy URL
/// final url = fileProxy('asset-id', 'image.jpg')
///   .width(800)
///   .format(ImageFormat.webp)
///   .build();
/// ```
class FairuSdk {
  final FairuClient _client;
  final FairuClientConfig config;

  late final AssetOperations assets;
  late final FolderOperations folders;
  late final GalleryOperations galleries;
  late final CopyrightOperations copyrights;
  late final LicenseOperations licenses;
  late final TenantOperations tenant;
  late final UploadOperations upload;

  FairuSdk({required this.config}) : _client = FairuClient(config: config) {
    assets = AssetOperations(_client);
    folders = FolderOperations(_client);
    galleries = GalleryOperations(_client);
    copyrights = CopyrightOperations(_client);
    licenses = LicenseOperations(_client);
    tenant = TenantOperations(_client);
    upload = UploadOperations(_client);
  }

  /// Get the underlying GraphQL client.
  FairuClient get client => _client;

  /// Execute a raw GraphQL query.
  Future<Map<String, dynamic>?> query(
    String document, {
    Map<String, dynamic>? variables,
  }) async {
    final result = await _client.query(document, variables: variables);
    return result.data;
  }

  /// Execute a raw GraphQL mutation.
  Future<Map<String, dynamic>?> mutate(
    String document, {
    Map<String, dynamic>? variables,
  }) async {
    final result = await _client.mutate(document, variables: variables);
    return result.data;
  }

  /// Clear the cache.
  void clearCache() {
    _client.clearCache();
  }
}
