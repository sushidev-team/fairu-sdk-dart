import '../client/fairu_client.dart';

/// Operations for managing tenants.
class TenantOperations {
  final FairuClient _client;

  TenantOperations(this._client);

  /// Get the current tenant information.
  Future<Map<String, dynamic>?> get() async {
    const query = r'''
      query FairuTenant {
        fairuTenant {
          id
          name
          use_ai
          use_ai_onupload
          ai_language
          force_file_alt
          force_file_description
          force_file_caption
          force_filce_copyright
          force_file_policy
          block_files_with_error
          force_license
          custom_domain
          custom_domain_verified
          custom_domain_status
          webhook_url
          webhook_type
          created_at
          updated_at
          trial_ends_at
        }
      }
    ''';

    final result = await _client.query(query);
    return result.data?['fairuTenant'] as Map<String, dynamic>?;
  }

  /// Update the current tenant settings.
  Future<Map<String, dynamic>?> update({
    String? name,
    bool? forceLicense,
    bool? useAi,
    bool? useAiOnUpload,
    String? avatarId,
    String? aiLanguage,
    bool? forceFileAlt,
    bool? forceFileDescription,
    bool? forceFileCaption,
    bool? forceFileCopyright,
    bool? forceFilePolicy,
    bool? blockFilesWithError,
    String? customDomain,
    bool? hideDotfiles,
  }) async {
    const mutation = r'''
      mutation UpdateFairuTenant(
        $name: String
        $force_license: Boolean
        $use_ai: Boolean
        $use_ai_onupload: Boolean
        $avatar_id: ID
        $ai_language: String
        $force_file_alt: Boolean
        $force_file_description: Boolean
        $force_file_caption: Boolean
        $force_file_copyright: Boolean
        $force_file_policy: Boolean
        $block_files_with_error: Boolean
        $custom_domain: String
        $hide_dotfiles: Boolean
      ) {
        updateFairuTenant(
          name: $name
          force_license: $force_license
          use_ai: $use_ai
          use_ai_onupload: $use_ai_onupload
          avatar_id: $avatar_id
          ai_language: $ai_language
          force_file_alt: $force_file_alt
          force_file_description: $force_file_description
          force_file_caption: $force_file_caption
          force_file_copyright: $force_file_copyright
          force_file_policy: $force_file_policy
          block_files_with_error: $block_files_with_error
          custom_domain: $custom_domain
          hide_dotfiles: $hide_dotfiles
        ) {
          id
          name
          use_ai
          force_file_policy
          custom_domain
        }
      }
    ''';

    final result = await _client.mutate(mutation, variables: {
      'name': name,
      'force_license': forceLicense,
      'use_ai': useAi,
      'use_ai_onupload': useAiOnUpload,
      'avatar_id': avatarId,
      'ai_language': aiLanguage,
      'force_file_alt': forceFileAlt,
      'force_file_description': forceFileDescription,
      'force_file_caption': forceFileCaption,
      'force_file_copyright': forceFileCopyright,
      'force_file_policy': forceFilePolicy,
      'block_files_with_error': blockFilesWithError,
      'custom_domain': customDomain,
      'hide_dotfiles': hideDotfiles,
    });

    return result.data?['updateFairuTenant'] as Map<String, dynamic>?;
  }

  /// Get health status.
  Future<Map<String, dynamic>?> healthCheck() async {
    const query = r'''
      query FairuHealthCheck {
        fairuHealthCheck {
          version
          healthy
        }
      }
    ''';

    final result = await _client.query(query);
    return result.data?['fairuHealthCheck'] as Map<String, dynamic>?;
  }

  /// Get supported domains.
  Future<List<String>> getSupportedDomains() async {
    const query = r'''
      query FairuSupportedDomains {
        fairuSupportedDomains
      }
    ''';

    final result = await _client.query(query);
    return (result.data?['fairuSupportedDomains'] as List?)?.cast<String>() ??
        [];
  }
}
