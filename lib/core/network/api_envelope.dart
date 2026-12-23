/// Contrat d'échange JSON avec l'API.
///
/// Succès : `{ "data": ... }`.
/// Erreur : `{ "message": "...", "errors": { "champ": ["..."] } }`.
library;

/// Erreur renvoyée par l'API.
class ApiError {
  const ApiError({required this.message, this.errors = const {}});

  /// Message utilisé quand l'API n'en fournit pas.
  static const String defaultMessage = 'Une erreur est survenue.';

  /// Lit une réponse d'erreur. Ne lève jamais d'exception.
  factory ApiError.fromJson(Map<String, dynamic> json) {
    final rawMessage = json['message'];
    final message = rawMessage is String && rawMessage.trim().isNotEmpty
        ? rawMessage
        : defaultMessage;

    final errors = <String, List<String>>{};
    final rawErrors = json['errors'];
    if (rawErrors is Map<String, dynamic>) {
      for (final entry in rawErrors.entries) {
        final value = entry.value;
        if (value is List) {
          final messages = value.whereType<String>().toList(growable: false);
          if (messages.isNotEmpty) {
            errors[entry.key] = messages;
          }
        }
      }
    }

    return ApiError(message: message, errors: Map.unmodifiable(errors));
  }

  /// Message d'erreur lisible.
  final String message;

  /// Messages par champ, vide si l'erreur ne porte pas sur des champs.
  final Map<String, List<String>> errors;

  /// Vrai si au moins un champ porte un message.
  bool get hasFieldErrors => errors.isNotEmpty;
}

/// Lit la valeur de la clé `data` d'une réponse de succès `{ "data": ... }`.
///
/// Renvoie `null` si le corps n'est pas un objet JSON ou si `data` est absent.
Object? extractData(Object? body) {
  if (body is Map<String, dynamic> && body.containsKey('data')) {
    return body['data'];
  }
  return null;
}
