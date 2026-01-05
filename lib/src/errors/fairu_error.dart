import 'package:graphql/client.dart';

/// Base error class for all Fairu SDK errors.
class FairuError implements Exception {
  final String message;
  final String? code;
  final Exception? originalError;

  FairuError(this.message, {this.code, this.originalError});

  /// Create a FairuError from a GraphQL OperationException.
  factory FairuError.fromOperationException(OperationException exception) {
    final graphqlErrors = exception.graphqlErrors;

    if (graphqlErrors.isNotEmpty) {
      final firstError = graphqlErrors.first;
      final extensions = firstError.extensions;
      final category = extensions?['category'] as String?;

      // Handle validation errors
      if (category == 'validation') {
        final validation = extensions?['validation'] as Map<String, dynamic>?;
        return ValidationError(
          firstError.message,
          validationErrors: validation?.map(
                (key, value) => MapEntry(
                  key,
                  (value as List).cast<String>(),
                ),
              ) ??
              {},
        );
      }

      // Handle authentication errors
      if (category == 'authentication') {
        return AuthenticationError(firstError.message);
      }

      // Return generic GraphQL error
      return GraphQLOperationError(graphqlErrors);
    }

    // Handle link/network errors
    if (exception.linkException != null) {
      return FairuError(
        'Network error: ${exception.linkException}',
        code: 'NETWORK_ERROR',
      );
    }

    return FairuError(exception.toString());
  }

  /// Check if this error is a network error.
  bool get isNetworkError => code == 'NETWORK_ERROR';

  @override
  String toString() => 'FairuError: $message';

  /// Convert error to a map for serialization.
  Map<String, dynamic> toJson() => {
        'name': runtimeType.toString(),
        'message': message,
        'code': code,
      };
}

/// Error class for validation failures.
class ValidationError extends FairuError {
  final Map<String, List<String>> validationErrors;

  ValidationError(
    String message, {
    this.validationErrors = const {},
  }) : super(message, code: 'VALIDATION_ERROR');

  /// Get errors for a specific field.
  List<String> getFieldErrors(String field) {
    return validationErrors[field] ?? [];
  }

  /// Check if a specific field has errors.
  bool hasFieldError(String field) {
    return validationErrors.containsKey(field);
  }

  /// Get all field names with errors.
  List<String> get fields => validationErrors.keys.toList();

  /// Get the first error message for a field.
  String? getFirstFieldError(String field) {
    final errors = validationErrors[field];
    return errors?.isNotEmpty == true ? errors!.first : null;
  }

  /// Get all error messages as a flat list.
  List<String> get allMessages {
    return validationErrors.values.expand((e) => e).toList();
  }

  /// Check if there are any validation errors.
  bool get hasErrors => validationErrors.isNotEmpty;

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'validationErrors': validationErrors,
      };
}

/// Error class for authentication failures.
class AuthenticationError extends FairuError {
  AuthenticationError([String message = 'Invalid or missing API token'])
      : super(message, code: 'AUTHENTICATION_ERROR');

  /// Check if this is an expired token error.
  bool get isTokenExpired => message.toLowerCase().contains('expired');

  /// Check if this is a missing token error.
  bool get isMissingToken => message.toLowerCase().contains('missing');
}

/// Error class for GraphQL-specific errors.
class GraphQLOperationError extends FairuError {
  final List<GraphQLError> graphqlErrors;

  GraphQLOperationError(this.graphqlErrors)
      : super(
          graphqlErrors.map((e) => e.message).join('; '),
          code: 'GRAPHQL_ERROR',
        );

  /// Get the first GraphQL error.
  GraphQLError? get firstError =>
      graphqlErrors.isNotEmpty ? graphqlErrors.first : null;

  /// Get all GraphQL errors.
  List<GraphQLError> get errors => graphqlErrors;

  /// Check if any errors are validation errors.
  bool get hasValidationErrors {
    return graphqlErrors.any(
      (e) => e.extensions?['category'] == 'validation',
    );
  }

  /// Get validation errors as a record of field names to error messages.
  Map<String, List<String>> getValidationErrors() {
    final validationErrors = <String, List<String>>{};

    for (final error in graphqlErrors) {
      final validation = error.extensions?['validation'] as Map<String, dynamic>?;
      if (validation != null) {
        validation.forEach((key, value) {
          validationErrors[key] = (value as List).cast<String>();
        });
      }
    }

    return validationErrors;
  }

  /// Check if any errors are authentication errors.
  bool get hasAuthenticationErrors {
    return graphqlErrors.any(
      (e) => e.extensions?['category'] == 'authentication',
    );
  }

  /// Get error paths.
  List<List<dynamic>?> get paths => graphqlErrors.map((e) => e.path).toList();

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'errors': graphqlErrors
            .map((e) => {
                  'message': e.message,
                  'path': e.path,
                  'extensions': e.extensions,
                })
            .toList(),
      };
}

/// Error class for network errors.
class NetworkError extends FairuError {
  NetworkError(String message) : super(message, code: 'NETWORK_ERROR');
}
