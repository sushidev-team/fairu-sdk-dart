import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;

import 'config.dart';
import '../errors/fairu_error.dart';

/// Main Fairu SDK client for GraphQL operations.
class FairuClient {
  final FairuClientConfig config;
  late final GraphQLClient _client;

  late final _AuthenticatedHttpClient _transport;
  FairuClient({required this.config, http.Client? httpClient}) {
    _transport = _AuthenticatedHttpClient(config, httpClient ?? http.Client());
    _client = _createClient();
  }

  GraphQLClient _createClient() {
    final httpLink = HttpLink(
      config.url,
      httpClient: _transport,
    );

    return GraphQLClient(
      link: httpLink,
      cache: GraphQLCache(),
    );
  }

  /// Get the underlying GraphQL client.
  GraphQLClient get client => _client;

  /// Execute a GraphQL query.
  Future<QueryResult> query(
    String document, {
    Map<String, dynamic>? variables,
    FetchPolicy? fetchPolicy,
  }) async {
    final options = QueryOptions(
      document: gql(document),
      variables: variables ?? {},
      fetchPolicy: fetchPolicy ?? FetchPolicy.cacheFirst,
    );

    final result = await _client.query(options);

    if (result.hasException) {
      throw FairuError.fromOperationException(result.exception!);
    }

    return result;
  }

  /// Execute a GraphQL mutation.
  Future<QueryResult> mutate(
    String document, {
    Map<String, dynamic>? variables,
    FetchPolicy? fetchPolicy,
  }) async {
    final options = MutationOptions(
      document: gql(document),
      variables: variables ?? {},
      fetchPolicy: fetchPolicy ?? FetchPolicy.networkOnly,
    );

    final result = await _client.mutate(options);

    if (result.hasException) {
      throw FairuError.fromOperationException(result.exception!);
    }

    return result;
  }

  void close() => _transport.close();

  /// Clear the cache.
  void clearCache() {
    _client.cache.store.reset();
  }
}

/// HTTP client that automatically adds authentication headers.
class _AuthenticatedHttpClient extends http.BaseClient {
  final FairuClientConfig config;
  final http.Client _inner;

  _AuthenticatedHttpClient(this.config, this._inner);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // Get token (static or dynamic)
    String? token = config.token;
    if (token == null && config.getToken != null) {
      token = await config.getToken!();
    }

    // Add Authorization header if token exists
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    // Add default headers
    request.headers['Content-Type'] = 'application/json';
    request.headers['Accept'] = 'application/json';

    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
  }
}
