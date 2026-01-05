import '../client/fairu_client.dart';
import '../models/paginator_info.dart';

/// Operations for managing licenses.
class LicenseOperations {
  final FairuClient _client;

  LicenseOperations(this._client);

  /// Find a license by ID.
  Future<Map<String, dynamic>?> find(String id) async {
    const query = r'''
      query FairuLicense($id: ID) {
        fairuLicense(id: $id) {
          id
          name
          type
          interval
          default
          active
          start
          end
          replace_license
          replace_date
          days
          created_at
          updated_at
          copyright {
            id
            name
          }
        }
      }
    ''';

    final result = await _client.query(query, variables: {'id': id});
    return result.data?['fairuLicense'] as Map<String, dynamic>?;
  }

  /// List licenses.
  Future<PaginatedResult<Map<String, dynamic>>> list({
    int page = 1,
    int perPage = 20,
  }) async {
    const query = r'''
      query FairuLicenses($page: Int, $perPage: Int) {
        fairuLicenses(page: $page, perPage: $perPage) {
          data {
            id
            name
            type
            interval
            default
            active
            start
            end
            replace_license
            replace_date
            days
            created_at
            updated_at
            copyright {
              id
              name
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
    });

    final data = result.data?['fairuLicenses'];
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

  /// Create a new license.
  Future<Map<String, dynamic>?> create({
    required String name,
    String? copyrightId,
    String? type,
    int? interval,
    bool? isDefault,
    bool? active,
    DateTime? start,
    DateTime? end,
    bool? replaceLicense,
    String? replaceLicenseId,
    DateTime? replaceDate,
    int? days,
  }) async {
    const mutation = r'''
      mutation CreateFairuLicense($data: FairuLicenseDTO!) {
        createFairuLicense(data: $data) {
          id
          name
          type
          interval
          default
          active
          start
          end
          replace_license
          replace_date
          days
          created_at
          updated_at
        }
      }
    ''';

    final data = <String, dynamic>{'name': name};
    if (copyrightId != null) data['copyright_id'] = copyrightId;
    if (type != null) data['type'] = type;
    if (interval != null) data['interval'] = interval;
    if (isDefault != null) data['default'] = isDefault;
    if (active != null) data['active'] = active;
    if (start != null) data['start'] = start.toIso8601String();
    if (end != null) data['end'] = end.toIso8601String();
    if (replaceLicense != null) data['replace_license'] = replaceLicense;
    if (replaceLicenseId != null) data['replace_license_id'] = replaceLicenseId;
    if (replaceDate != null) {
      data['replace_date'] = replaceDate.toIso8601String();
    }
    if (days != null) data['days'] = days;

    final result = await _client.mutate(mutation, variables: {'data': data});
    return result.data?['createFairuLicense'] as Map<String, dynamic>?;
  }

  /// Update a license.
  Future<Map<String, dynamic>?> update({
    required String id,
    String? name,
    String? copyrightId,
    String? type,
    int? interval,
    bool? isDefault,
    bool? active,
    DateTime? start,
    DateTime? end,
    bool? replaceLicense,
    String? replaceLicenseId,
    DateTime? replaceDate,
    int? days,
  }) async {
    const mutation = r'''
      mutation UpdateFairuLicense($data: FairuLicenseDTO!) {
        updateFairuLicense(data: $data) {
          id
          name
          type
          interval
          default
          active
          start
          end
          replace_license
          replace_date
          days
          created_at
          updated_at
        }
      }
    ''';

    final data = <String, dynamic>{'id': id};
    if (name != null) data['name'] = name;
    if (copyrightId != null) data['copyright_id'] = copyrightId;
    if (type != null) data['type'] = type;
    if (interval != null) data['interval'] = interval;
    if (isDefault != null) data['default'] = isDefault;
    if (active != null) data['active'] = active;
    if (start != null) data['start'] = start.toIso8601String();
    if (end != null) data['end'] = end.toIso8601String();
    if (replaceLicense != null) data['replace_license'] = replaceLicense;
    if (replaceLicenseId != null) data['replace_license_id'] = replaceLicenseId;
    if (replaceDate != null) {
      data['replace_date'] = replaceDate.toIso8601String();
    }
    if (days != null) data['days'] = days;

    final result = await _client.mutate(mutation, variables: {'data': data});
    return result.data?['updateFairuLicense'] as Map<String, dynamic>?;
  }

  /// Delete a license.
  Future<bool> delete(String id, {bool? deleteAssets}) async {
    const mutation = r'''
      mutation DeleteFairuLicense($id: ID!, $deleteAssets: Boolean) {
        deleteFairuLicense(id: $id, deleteAssets: $deleteAssets)
      }
    ''';

    final result = await _client.mutate(mutation, variables: {
      'id': id,
      'deleteAssets': deleteAssets,
    });
    return result.data?['deleteFairuLicense'] as bool? ?? false;
  }
}
