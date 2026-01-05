import '../client/fairu_client.dart';
import '../models/paginator_info.dart';

/// Operations for managing galleries.
class GalleryOperations {
  final FairuClient _client;

  GalleryOperations(this._client);

  /// Find a gallery by ID.
  Future<Map<String, dynamic>?> find(String id) async {
    const query = r'''
      query FairuGallery($id: ID!) {
        fairuGallery(id: $id) {
          id
          name
          description
          date
          location
          sorting_direction
          sorting_field
          copyright_text
          active
          exclude_from_list
          cover_image {
            id
            name
            url
            width
            height
            blurhash
          }
          items {
            id
            name
            url
            width
            height
            blurhash
            alt
            caption
          }
          copyrights {
            id
            name
          }
        }
      }
    ''';

    final result = await _client.query(query, variables: {'id': id});
    return result.data?['fairuGallery'] as Map<String, dynamic>?;
  }

  /// List galleries.
  Future<PaginatedResult<Map<String, dynamic>>> list({
    required List<String> tenantIds,
    int page = 1,
    int perPage = 20,
    String? from,
    String? until,
    String? search,
    String? orderBy,
    String? orderDirection,
  }) async {
    const query = r'''
      query FairuGalleries($tenants: [ID!]!, $page: Int, $perPage: Int, $from: String, $until: String, $search: String, $orderBy: String, $orderDirection: String) {
        fairuGalleries(tenants: $tenants, page: $page, perPage: $perPage, from: $from, until: $until, search: $search, orderBy: $orderBy, orderDirection: $orderDirection) {
          data {
            id
            name
            description
            date
            location
            active
            exclude_from_list
            cover_image {
              id
              url
              blurhash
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
      'tenants': tenantIds,
      'page': page,
      'perPage': perPage,
      'from': from,
      'until': until,
      'search': search,
      'orderBy': orderBy,
      'orderDirection': orderDirection,
    });

    final data = result.data?['fairuGalleries'];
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

  /// Create a new gallery.
  Future<Map<String, dynamic>?> create({
    required String name,
    String? folderId,
    String? description,
    String? location,
    DateTime? date,
    bool? active,
    bool? excludeFromList,
    String? sortingField,
    String? sortingDirection,
  }) async {
    const mutation = r'''
      mutation CreateFairuGallery($data: FairuGalleryDTO!) {
        createFairuGallery(data: $data) {
          id
          name
          description
          date
          location
          active
          exclude_from_list
          sorting_field
          sorting_direction
        }
      }
    ''';

    final data = <String, dynamic>{'name': name};
    if (folderId != null) data['folder_id'] = folderId;
    if (description != null) data['description'] = description;
    if (location != null) data['location'] = location;
    if (date != null) data['date'] = date.toIso8601String();
    if (active != null) data['active'] = active;
    if (excludeFromList != null) data['exclude_from_list'] = excludeFromList;
    if (sortingField != null) data['sorting_field'] = sortingField;
    if (sortingDirection != null) data['sorting_direction'] = sortingDirection;

    final result = await _client.mutate(mutation, variables: {'data': data});
    return result.data?['createFairuGallery'] as Map<String, dynamic>?;
  }

  /// Update a gallery.
  Future<Map<String, dynamic>?> update({
    required String id,
    String? name,
    String? folderId,
    String? description,
    String? location,
    DateTime? date,
    bool? active,
    bool? excludeFromList,
    String? sortingField,
    String? sortingDirection,
  }) async {
    const mutation = r'''
      mutation UpdateFairuGallery($data: FairuGalleryDTO!) {
        updateFairuGallery(data: $data) {
          id
          name
          description
          date
          location
          active
          exclude_from_list
          sorting_field
          sorting_direction
        }
      }
    ''';

    final data = <String, dynamic>{'id': id};
    if (name != null) data['name'] = name;
    if (folderId != null) data['folder_id'] = folderId;
    if (description != null) data['description'] = description;
    if (location != null) data['location'] = location;
    if (date != null) data['date'] = date.toIso8601String();
    if (active != null) data['active'] = active;
    if (excludeFromList != null) data['exclude_from_list'] = excludeFromList;
    if (sortingField != null) data['sorting_field'] = sortingField;
    if (sortingDirection != null) data['sorting_direction'] = sortingDirection;

    final result = await _client.mutate(mutation, variables: {'data': data});
    return result.data?['updateFairuGallery'] as Map<String, dynamic>?;
  }

  /// Delete a gallery.
  Future<bool> delete(String id) async {
    const mutation = r'''
      mutation DeleteFairuGallery($id: ID!) {
        deleteFairuGallery(id: $id)
      }
    ''';

    final result = await _client.mutate(mutation, variables: {'id': id});
    return result.data?['deleteFairuGallery'] as bool? ?? false;
  }

  /// Create a shareable link for a gallery.
  Future<String?> createShareLink(String id) async {
    const mutation = r'''
      mutation CreateFairuGalleryShareLink($id: ID!) {
        createFairuGalleryShareLink(id: $id)
      }
    ''';

    final result = await _client.mutate(mutation, variables: {'id': id});
    return result.data?['createFairuGalleryShareLink'] as String?;
  }
}
