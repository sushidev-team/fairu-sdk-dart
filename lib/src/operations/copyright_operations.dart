import '../client/fairu_client.dart';
import '../models/paginator_info.dart';

/// Operations for managing copyrights.
class CopyrightOperations {
  final FairuClient _client;

  CopyrightOperations(this._client);

  /// Find a copyright by ID.
  Future<Map<String, dynamic>?> find(String id) async {
    const query = r'''
      query FairuCopyright($id: ID) {
        fairuCopyright(id: $id) {
          id
          name
          email
          phone
          website
          active
          blocked
          created_at
          updated_at
        }
      }
    ''';

    final result = await _client.query(query, variables: {'id': id});
    return result.data?['fairuCopyright'] as Map<String, dynamic>?;
  }

  /// List copyrights.
  Future<PaginatedResult<Map<String, dynamic>>> list({
    int page = 1,
    int perPage = 20,
  }) async {
    const query = r'''
      query FairuCopyrights($page: Int, $perPage: Int) {
        fairuCopyrights(page: $page, perPage: $perPage) {
          data {
            id
            name
            email
            phone
            website
            active
            blocked
            created_at
            updated_at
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
    });

    final data = result.data?['fairuCopyrights'];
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

  /// Create a new copyright.
  Future<Map<String, dynamic>?> create({
    required String name,
    String? email,
    String? phone,
    String? website,
    bool? active,
    bool? blocked,
  }) async {
    const mutation = r'''
      mutation CreateFairuCopyright($data: FairuCopyrightDTO!) {
        createFairuCopyright(data: $data) {
          id
          name
          email
          phone
          website
          active
          blocked
          created_at
          updated_at
        }
      }
    ''';

    final data = <String, dynamic>{'name': name};
    if (email != null) data['email'] = email;
    if (phone != null) data['phone'] = phone;
    if (website != null) data['website'] = website;
    if (active != null) data['active'] = active;
    if (blocked != null) data['blocked'] = blocked;

    final result = await _client.mutate(mutation, variables: {'data': data});
    return result.data?['createFairuCopyright'] as Map<String, dynamic>?;
  }

  /// Update a copyright.
  Future<Map<String, dynamic>?> update({
    required String id,
    String? name,
    String? email,
    String? phone,
    String? website,
    bool? active,
    bool? blocked,
  }) async {
    const mutation = r'''
      mutation UpdateFairuCopyright($data: FairuCopyrightDTO!) {
        updateFairuCopyright(data: $data) {
          id
          name
          email
          phone
          website
          active
          blocked
          created_at
          updated_at
        }
      }
    ''';

    final data = <String, dynamic>{'id': id};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    if (phone != null) data['phone'] = phone;
    if (website != null) data['website'] = website;
    if (active != null) data['active'] = active;
    if (blocked != null) data['blocked'] = blocked;

    final result = await _client.mutate(mutation, variables: {'data': data});
    return result.data?['updateFairuCopyright'] as Map<String, dynamic>?;
  }

  /// Delete a copyright.
  Future<bool> delete(
    String id, {
    bool? deleteAssets,
    bool? deleteLicenses,
  }) async {
    const mutation = r'''
      mutation DeleteFairuCopyright($id: ID!, $deleteAssets: Boolean, $deleteLicenses: Boolean) {
        deleteFairuCopyright(id: $id, deleteAssets: $deleteAssets, deleteLicenses: $deleteLicenses)
      }
    ''';

    final result = await _client.mutate(mutation, variables: {
      'id': id,
      'deleteAssets': deleteAssets,
      'deleteLicenses': deleteLicenses,
    });
    return result.data?['deleteFairuCopyright'] as bool? ?? false;
  }
}
