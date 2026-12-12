import 'package:graphql/client.dart';
import '../client/fairu_client.dart';
import '../errors/fairu_error.dart';

part 'catalog.g.dart';

class ApiDescriptor {
  final String field;
  final String kind;
  final Map<String, String> args;
  final List<String> requiredArguments;
  final String source;
  // Parsed once per operation per isolate, never with user-supplied values.
  late final _document = gql(source);
  ApiDescriptor(
      this.field, this.kind, this.args, this.requiredArguments, this.source);
}

class ApiOperations {
  final FairuClient _client;
  ApiOperations(this._client);

  static Iterable<ApiDescriptor> discover(
      {String term = '', bool includeMutations = false}) {
    final search = term.toLowerCase();
    return _catalog.values.where((op) =>
        (includeMutations || op.kind == 'query') &&
        op.field.toLowerCase().contains(search));
  }

  /// Returns the root field, including nullable, scalar and list results.
  Future<dynamic> execute(String name,
      [Map<String, dynamic> variables = const {}]) async {
    final op = _catalog[name];
    if (op == null) throw ArgumentError('Unknown Fairu operation');
    if (variables.keys.any((key) => !op.args.containsKey(key)) ||
        op.requiredArguments.any((key) => variables[key] == null)) {
      throw ArgumentError('Invalid arguments for $name');
    }
    final result = op.kind == 'query'
        ? await _client.client.query(QueryOptions(
            document: op._document,
            variables: variables,
            fetchPolicy: FetchPolicy.noCache))
        : await _client.client.mutate(MutationOptions(
            document: op._document,
            variables: variables,
            fetchPolicy: FetchPolicy.noCache));
    if (result.hasException) {
      throw FairuError.fromOperationException(result.exception!);
    }
    if (result.data?.containsKey(op.field) != true) {
      throw FairuError('Missing field in Fairu response');
    }
    if (op.kind == 'mutation') _client.clearCache();
    return result.data![op.field];
  }
}
