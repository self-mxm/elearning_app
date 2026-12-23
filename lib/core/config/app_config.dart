/// Configuration de l'application.
///
/// L'adresse de base de l'API se surcharge au lancement :
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1`
/// (émulateur Android).
abstract final class AppConfig {
  /// Adresse de base de l'API, préfixe `/api/v1` inclus.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1',
  );

  /// Délai d'expiration d'une requête HTTP.
  static const Duration requestTimeout = Duration(seconds: 15);
}
