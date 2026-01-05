/// Configuration for the Fairu client.
class FairuClientConfig {
  /// GraphQL API URL.
  /// Default: https://fairu.app/graphql
  final String url;

  /// Static API token for authentication.
  final String? token;

  /// Dynamic token provider for authentication.
  /// Use this when the token might change (e.g., after refresh).
  final Future<String?> Function()? getToken;

  /// FileProxy base URL for image transformations.
  /// Default: https://files.fairu.app
  final String fileProxyUrl;

  /// Request timeout in milliseconds.
  /// Default: 30000 (30 seconds)
  final int timeout;

  /// Whether to enable request logging.
  final bool enableLogging;

  FairuClientConfig({
    this.url = 'https://fairu.app/graphql',
    this.token,
    this.getToken,
    this.fileProxyUrl = 'https://files.fairu.app',
    this.timeout = 30000,
    this.enableLogging = false,
  });

  /// Copy with new values.
  FairuClientConfig copyWith({
    String? url,
    String? token,
    Future<String?> Function()? getToken,
    String? fileProxyUrl,
    int? timeout,
    bool? enableLogging,
  }) {
    return FairuClientConfig(
      url: url ?? this.url,
      token: token ?? this.token,
      getToken: getToken ?? this.getToken,
      fileProxyUrl: fileProxyUrl ?? this.fileProxyUrl,
      timeout: timeout ?? this.timeout,
      enableLogging: enableLogging ?? this.enableLogging,
    );
  }
}
