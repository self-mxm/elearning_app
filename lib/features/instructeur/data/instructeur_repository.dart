import '../../../core/network/api_client.dart';
import '../models/instructeur.dart';

/// Appels HTTP de l'espace instructeur indépendant (API 08).
class InstructeurRepository {
  InstructeurRepository({required this._apiClient});

  final ApiClient _apiClient;

  Future<InstructeurProfil> fetchProfil() async {
    final data = await _apiClient.get('instructeur/profil');
    return _parseProfil(data);
  }

  Future<InstructeurProfil> activerProfil({
    String? nom,
    String? photo,
    String? bio,
  }) async {
    final body = <String, Object?>{};
    if (nom != null) {
      body['nom'] = nom.trim();
    }
    if (photo != null && photo.trim().isNotEmpty) {
      body['photo'] = photo.trim();
    }
    if (bio != null && bio.trim().isNotEmpty) {
      body['bio'] = bio.trim();
    }
    final data = await _apiClient.post('instructeur/profil', body);
    return _parseProfil(data);
  }

  Future<InstructeurProfil> modifierProfil({
    required String nom,
    String? photo,
    String? bio,
  }) async {
    final data = await _apiClient.patch('instructeur/profil', {
      'nom': nom.trim(),
      'photo': _cleanNullable(photo),
      'bio': _cleanNullable(bio),
    });
    return _parseProfil(data);
  }

  Future<List<InstructeurCours>> fetchCours() async {
    final data = await _apiClient.get('instructeur/cours');
    if (data is! List) {
      throw const FormatException('Réponse liste de cours invalide.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(InstructeurCours.fromJson)
        .toList(growable: false);
  }

  Future<InstructeurCours> fetchCoursDetail(int coursId) async {
    final data = await _apiClient.get('instructeur/cours/$coursId');
    return _parseCours(data);
  }

  Future<InstructeurCours> creerCours(CoursSaisie saisie) async {
    final data = await _apiClient.post('instructeur/cours', saisie.toJson());
    return _parseCours(data);
  }

  Future<InstructeurCours> modifierCours(
    int coursId,
    CoursSaisie saisie,
  ) async {
    final data = await _apiClient.patch(
      'instructeur/cours/$coursId',
      saisie.toJson(),
    );
    return _parseCours(data);
  }

  Future<InstructeurCours> publierCours(int coursId) async {
    final data = await _apiClient.post('instructeur/cours/$coursId/publier');
    return _parseCours(data);
  }

  /// Enregistre une demande de retrait et renvoie le statut renvoyé par l'API.
  Future<String> demanderRetrait(int coursId) async {
    final data = await _apiClient.post('instructeur/cours/$coursId/retirer');
    if (data is Map<String, dynamic> && data['statut'] is String) {
      return data['statut'] as String;
    }
    return 'retrait_demande';
  }

  Future<List<StatistiquesCours>> fetchStatistiques() async {
    final data = await _apiClient.get('instructeur/statistiques');
    if (data is! List) {
      throw const FormatException('Réponse statistiques invalide.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(StatistiquesCours.fromJson)
        .toList(growable: false);
  }

  static InstructeurProfil _parseProfil(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse profil instructeur invalide.');
    }
    return InstructeurProfil.fromJson(data);
  }

  static InstructeurCours _parseCours(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse cours instructeur invalide.');
    }
    return InstructeurCours.fromJson(data);
  }

  static String? _cleanNullable(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
