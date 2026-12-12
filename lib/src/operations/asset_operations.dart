import '../client/fairu_client.dart';
import '../models/paginator_info.dart';

/// Operations for managing assets (files).
class AssetOperations {
  final FairuClient _client;

  AssetOperations(this._client);

  /// Find an asset by ID.
  Future<Map<String, dynamic>?> find(String id) async {
    const query = r'''
      query FairuFile($id: ID!) {
        fairuFile(id: $id) {
          id
          name
          mime
          alt
          caption
          description
          copyright_text
          blocked
          url
          width
          height
          original_width
          original_height
          blurhash
          focal_point
          created_at
          updated_at
          has_error
          versions
          size
          copyrights {
            id
            name
            email
            active
          }
          licenses {
            id
            name
            type
            active
            start
            end
          }
        }
      }
    ''';

    final result = await _client.query(query, variables: {'id': id});
    return result.data?['fairuFile'] as Map<String, dynamic>?;
  }

  /// Find an asset by path.
  Future<Map<String, dynamic>?> findByPath(String path) async {
    const query = r'''
      query FairuFileByPath($path: String!) {
        fairuFileByPath(path: $path) {
          id
          name
          mime
          alt
          caption
          description
          blocked
          url
          width
          height
          blurhash
          focal_point
          created_at
          updated_at
          size
        }
      }
    ''';

    final result = await _client.query(query, variables: {'path': path});
    return result.data?['fairuFileByPath'] as Map<String, dynamic>?;
  }

  /// List assets with pagination.
  Future<PaginatedResult<Map<String, dynamic>>> list({
    int page = 1,
    int perPage = 20,
    String? folderId,
  }) async {
    const query = r'''
      query FairuFiles($page: Int, $perPage: Int, $folder: ID) {
        fairuFiles(page: $page, perPage: $perPage, folder: $folder) {
          data {
            id
            name
            mime
            alt
            caption
            blocked
            url
            width
            height
            blurhash
            focal_point
            created_at
            updated_at
            size
          }
          paginatorInfo {
            total
            count
            perPage
            currentPage
            lastPage
            hasMorePages
          }
        }
      }
    ''';

    final result = await _client.query(query, variables: {
      'page': page,
      'perPage': perPage,
      'folder': folderId,
    });

    final data = result.data?['fairuFiles'];
    final items = (data?['data'] as List?)
            ?.map((e) => e as Map<String, dynamic>)
            .toList() ??
        [];

    return PaginatedResult(
      data: items,
      paginatorInfo: PaginatorInfo.fromJson(
        data?['paginatorInfo'] ?? {},
      ),
    );
  }

  /// Search for assets.
  Future<PaginatedResult<Map<String, dynamic>>> search({
    required String searchTerm,
    int page = 1,
    int perPage = 20,
    String? orderBy,
    String? orderDirection,
  }) async {
    const query = r'''
      query FairuSearch($page: Int, $perPage: Int, $search: String!, $orderBy: String, $orderDirection: FairuSortingDirection) {
        fairuSearch(page: $page, perPage: $perPage, search: $search, orderBy: $orderBy, orderDirection: $orderDirection) {
          data {
            id
            name
            mime
            alt
            caption
            blocked
            url
            width
            height
            blurhash
            focal_point
            created_at
            updated_at
            size
          }
          paginatorInfo {
            total
            count
            perPage
            currentPage
            lastPage
            hasMorePages
          }
        }
      }
    ''';

    final result = await _client.query(query, variables: {
      'page': page,
      'perPage': perPage,
      'search': searchTerm,
      'orderBy': orderBy,
      'orderDirection': orderDirection,
    });

    final data = result.data?['fairuSearch'];
    final items = (data?['data'] as List?)
            ?.map((e) => e as Map<String, dynamic>)
            .toList() ??
        [];

    return PaginatedResult(
      data: items,
      paginatorInfo: PaginatorInfo.fromJson(
        data?['paginatorInfo'] ?? {},
      ),
    );
  }

  /// Get multiple assets by IDs.
  Future<List<Map<String, dynamic>>> findMany(List<String> ids) async {
    const query = r'''
      query FairuMultipleFiles($ids: [ID!]) {
        fairuMultipleFiles(ids: $ids) {
          id
          name
          mime
          alt
          caption
          blocked
          url
          width
          height
          blurhash
          focal_point
          created_at
          updated_at
          size
        }
      }
    ''';

    final result = await _client.query(query, variables: {'ids': ids});
    return (result.data?['fairuMultipleFiles'] as List?)
            ?.map((e) => e as Map<String, dynamic>)
            .toList() ??
        [];
  }

  /// Calculate total size in bytes for a list of file IDs.
  Future<int> getTotalSize(List<String> ids) async {
    const query = r'''
      query FairuFilesTotalSize($ids: [ID!]!) {
        fairuFilesTotalSize(ids: $ids)
      }
    ''';

    final result = await _client.query(query, variables: {'ids': ids});
    return (result.data?['fairuFilesTotalSize'] as num?)?.toInt() ?? 0;
  }

  /// Update an asset.
  Future<Map<String, dynamic>?> update({
    required String id,
    String? name,
    String? alt,
    String? caption,
    String? description,
    String? focalPoint,
    List<String>? copyrightIds,
    List<String>? licenseIds,
    bool? blocked,
  }) async {
    const mutation = r'''
      mutation UpdateFairuFile($data: FairuFileDTO!) {
        updateFairuFile(data: $data) {
          id
          name
          mime
          alt
          caption
          description
          blocked
          url
          focal_point
          updated_at
        }
      }
    ''';

    final data = <String, dynamic>{'id': id};
    if (name != null) data['name'] = name;
    if (alt != null) data['alt'] = alt;
    if (caption != null) data['caption'] = caption;
    if (description != null) data['description'] = description;
    if (focalPoint != null) data['focal_point'] = focalPoint;
    if (copyrightIds != null) data['copyrightIds'] = copyrightIds;
    if (licenseIds != null) data['licenseIds'] = licenseIds;
    if (blocked != null) data['blocked'] = blocked;

    final result = await _client.mutate(mutation, variables: {'data': data});
    return result.data?['updateFairuFile'] as Map<String, dynamic>?;
  }

  /// Delete an asset.
  Future<bool> delete(String id) async {
    const mutation = r'''
      mutation DeleteFairuFile($id: ID!) {
        deleteFairuFile(id: $id)
      }
    ''';

    final result = await _client.mutate(mutation, variables: {'id': id});
    return result.data?['deleteFairuFile'] as bool? ?? false;
  }

  /// Block an asset.
  Future<bool> block(String id) async {
    const mutation = r'''
      mutation BlockFairuFile($id: ID!) {
        blockFairuFile(id: $id)
      }
    ''';

    final result = await _client.mutate(mutation, variables: {'id': id});
    return result.data?['blockFairuFile'] as bool? ?? false;
  }

  /// Unblock an asset.
  Future<bool> unblock(String id) async {
    const mutation = r'''
      mutation UnblockFairuFile($id: ID!) {
        unblockFairuFile(id: $id)
      }
    ''';

    final result = await _client.mutate(mutation, variables: {'id': id});
    return result.data?['unblockFairuFile'] as bool? ?? false;
  }

  /// Rename an asset.
  Future<Map<String, dynamic>?> rename(String id, String name) async {
    const mutation = r'''
      mutation RenameFairuFile($id: ID!, $name: String!) {
        renameFairuFile(id: $id, name: $name) {
          id
          name
          url
        }
      }
    ''';

    final result = await _client.mutate(
      mutation,
      variables: {'id': id, 'name': name},
    );
    return result.data?['renameFairuFile'] as Map<String, dynamic>?;
  }

  /// Move an asset to a different folder.
  Future<bool> move(String id, {String? parentId}) async {
    const mutation = r'''
      mutation MoveFairuFile($id: ID!, $parent: ID) {
        moveFairuFile(id: $id, parent: $parent)
      }
    ''';

    final result = await _client.mutate(
      mutation,
      variables: {'id': id, 'parent': parentId},
    );
    return result.data?['moveFairuFile'] as bool? ?? false;
  }

  /// Duplicate an asset.
  Future<bool> duplicate(String id, {String? parentId}) async {
    const mutation = r'''
      mutation DuplicateFairuFile($id: ID!, $parent: ID) {
        duplicateFairuFile(id: $id, parent: $parent)
      }
    ''';

    final result = await _client.mutate(
      mutation,
      variables: {'id': id, 'parent': parentId},
    );
    return result.data?['duplicateFairuFile'] as bool? ?? false;
  }
}
