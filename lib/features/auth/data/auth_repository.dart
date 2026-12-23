import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../models/utilisateur.dart';

/// Appels HTTP et accès au jeton pour l'authentification et le compte courant.
class AuthRepository {
  AuthRepository({
    required this._apiClient,
    required this._tokenStorage,
  });

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<String?> readStoredToken() => _tokenStorage.read();

  Future<void> clearToken() => _tokenStorage.clear();

  Future<Utilisateur> register({
    required String nom,
    required String email,
    required String motDePasse,
  }) async {
    final data = await _apiClient.post('auth/register', {
      'nom': nom.trim(),
      'email': email.trim(),
      'mot_de_passe': motDePasse,
    });
    final session = _parseSession(data);
    await _tokenStorage.write(session.token);
    return session.utilisateur;
  }

  Future<Utilisateur> login({
    required String email,
    required String motDePasse,
  }) async {
    final data = await _apiClient.post('auth/login', {
      'email': email.trim(),
      'mot_de_passe': motDePasse,
    });
    final session = _parseSession(data);
    await _tokenStorage.write(session.token);
    return session.utilisateur;
  }

  Future<Utilisateur> me() async {
    final data = await _apiClient.get('auth/me');
    return _parseUtilisateur(data);
  }

  Future<Utilisateur> updateProfile({
    String? nom,
    int? objectifQuotidienLecons,
    bool updateObjectif = false,
  }) async {
    final body = <String, Object?>{};
    if (nom != null) {
      body['nom'] = nom.trim();
    }
    if (updateObjectif) {
      body['objectif_quotidien_lecons'] = objectifQuotidienLecons;
    }
    final data = await _apiClient.patch('auth/me', body);
    return _parseUtilisateur(data);
  }

  Future<void> logout() async {
    try {
      await _apiClient.post('auth/logout');
    } finally {
      await _tokenStorage.clear();
    }
  }

  static AuthSession _parseSession(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse de session invalide.');
    }
    return AuthSession.fromJson(data);
  }

  static Utilisateur _parseUtilisateur(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse utilisateur invalide.');
    }
    return Utilisateur.fromJson(data);
  }
}
