import '../client/fairu_client.dart';
import '../models/paginator_info.dart';

/// Operations for managing folders.
class FolderOperations {
  final FairuClient _client;

  FolderOperations(this._client);

  /// Get folder contents (files and subfolders).
  Future<PaginatedResult<Map<String, dynamic>>> getContent({
    String? folderId,
    int page = 1,
    int perPage = 20,
    String? search,
    bool? globalSearch,
    String? orderBy,
    String? orderDirection,
    bool? onlyFolder,
  }) async {
    const query = r'''
      query FairuFolder($page: Int, $perPage: Int, $folder: ID, $search: String, $globalSearch: Boolean, $orderBy: String, $orderDirection: FairuSortingDirection, $onlyFolder: Boolean) {
        fairuFolder(page: $page, perPage: $perPage, folder: $folder, search: $search, globalSearch: $globalSearch, orderBy: $orderBy, orderDirection: $orderDirection, onlyFolder: $onlyFolder) {
          data {
            ... on FairuAsset {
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
            ... on FairuFolder {
              id
              name
              created_at
              updated_at
              auto_assign_copyright
            }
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
      'search': search,
      'globalSearch': globalSearch,
      'orderBy': orderBy,
      'orderDirection': orderDirection,
      'onlyFolder': onlyFolder,
    });

    final data = result.data?['fairuFolder'];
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

  /// Find a folder by path.
  Future<Map<String, dynamic>?> findByPath(String path) async {
    const query = r'''
      query FairuFolderByPath($path: String!) {
        fairuFolderByPath(path: $path) {
          id
          name
          created_at
          updated_at
          auto_assign_copyright
          copyrights {
            id
            name
          }
        }
      }
    ''';

    final result = await _client.query(query, variables: {'path': path});
    return result.data?['fairuFolderByPath'] as Map<String, dynamic>?;
  }

  /// Create a new folder.
  Future<Map<String, dynamic>?> create({
    required String name,
    String? parentId,
    bool? autoAssignCopyright,
    List<String>? copyrightIds,
  }) async {
    const mutation = r'''
      mutation CreateFairuFolder($data: FairuFolderDTO!) {
        createFairuFolder(data: $data) {
          id
          name
          created_at
          updated_at
          auto_assign_copyright
        }
      }
    ''';

    final data = <String, dynamic>{'name': name};
    if (parentId != null) data['parent'] = parentId;
    if (autoAssignCopyright != null) {
      data['autoAssignCopyright'] = autoAssignCopyright;
    }
    if (copyrightIds != null) data['copyrightIds'] = copyrightIds;

    final result = await _client.mutate(mutation, variables: {'data': data});
    return result.data?['createFairuFolder'] as Map<String, dynamic>?;
  }

  /// Update a folder.
  Future<Map<String, dynamic>?> update({
    required String id,
    String? name,
    String? parentId,
    bool? autoAssignCopyright,
    List<String>? copyrightIds,
  }) async {
    const mutation = r'''
      mutation UpdateFairuFolder($data: FairuFolderDTO!) {
        updateFairuFolder(data: $data) {
          id
          name
          created_at
          updated_at
          auto_assign_copyright
        }
      }
    ''';

    final data = <String, dynamic>{'id': id};
    if (name != null) data['name'] = name;
    if (parentId != null) data['parent'] = parentId;
    if (autoAssignCopyright != null) {
      data['autoAssignCopyright'] = autoAssignCopyright;
    }
    if (copyrightIds != null) data['copyrightIds'] = copyrightIds;

    final result = await _client.mutate(mutation, variables: {'data': data});
    return result.data?['updateFairuFolder'] as Map<String, dynamic>?;
  }

  /// Delete a folder.
  Future<bool> delete(String id) async {
    const mutation = r'''
      mutation DeleteFairuFolder($id: ID!) {
        deleteFairuFolder(id: $id)
      }
    ''';

    final result = await _client.mutate(mutation, variables: {'id': id});
    return result.data?['deleteFairuFolder'] as bool? ?? false;
  }

  /// Rename a folder.
  Future<Map<String, dynamic>?> rename(String id, String name) async {
    const mutation = r'''
      mutation RenameFairuFolder($id: ID!, $name: String!) {
        renameFairuFolder(id: $id, name: $name) {
          id
          name
        }
      }
    ''';

    final result = await _client.mutate(
      mutation,
      variables: {'id': id, 'name': name},
    );
    return result.data?['renameFairuFolder'] as Map<String, dynamic>?;
  }

  /// Move a folder to a different parent.
  Future<bool> move(String id, {String? parentId}) async {
    const mutation = r'''
      mutation MoveFairuFolder($id: ID!, $parent: ID) {
        moveFairuFolder(id: $id, parent: $parent)
      }
    ''';

    final result = await _client.mutate(
      mutation,
      variables: {'id': id, 'parent': parentId},
    );
    return result.data?['moveFairuFolder'] as bool? ?? false;
  }
}
