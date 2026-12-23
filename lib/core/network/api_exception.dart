import 'api_envelope.dart';

/// Erreur renvoyée par l'API (réponse HTTP d'erreur).
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.errors = const {},
    this.payload,
  });

  /// Construit l'exception depuis une réponse d'erreur de l'API.
  ///
  /// Si le corps n'est pas l'enveloppe d'erreur, le message générique de
  /// [ApiError] est utilisé.
  factory ApiException.fromError(int statusCode, Object? body) {
    final error = body is Map<String, dynamic>
        ? ApiError.fromJson(body)
        : ApiError.fromJson(const {});
    final payload = body is Map<String, dynamic> && body.containsKey('data')
        ? body['data']
        : null;
    return ApiException(
      statusCode: statusCode,
      message: error.message,
      errors: error.errors,
      payload: payload,
    );
  }

  /// Code HTTP (401, 403, 404, 422...).
  final int statusCode;

  /// Message lisible.
  final String message;

  /// Messages par champ (souvent pour un 422).
  final Map<String, List<String>> errors;

  /// Valeur de `data` si le corps d'erreur en contient une.
  final Object? payload;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Erreur sans réponse de l'API (serveur absent, connexion coupée, délai).
class NetworkException implements Exception {
  const NetworkException({this.message = defaultMessage});

  static const String defaultMessage =
      'La connexion au serveur a échoué. Vérifiez votre connexion.';

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}
