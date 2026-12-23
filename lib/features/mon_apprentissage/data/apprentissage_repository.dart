import '../../../core/network/api_client.dart';
import '../../catalogue/models/cours.dart';
import '../models/apprentissage.dart';

/// Appels HTTP authentifiés pour inscriptions, progression et feedbacks.
class ApprentissageRepository {
  ApprentissageRepository({required this._apiClient});

  final ApiClient _apiClient;

  Future<MyLearningData> fetchMyLearning({String? statut}) async {
    final query = (statut != null && statut.isNotEmpty) ? '?statut=$statut' : '';
    final data = await _apiClient.get('inscriptions$query');
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse inscriptions invalide.');
    }
    return MyLearningData.fromJson(data);
  }

  Future<int> enroll(int coursId) async {
    final data = await _apiClient.post('cours/$coursId/inscriptions');
    if (data is! Map<String, dynamic> || data['id'] is! int) {
      throw const FormatException('Réponse inscription invalide.');
    }
    return data['id'] as int;
  }

  Future<void> unenroll(int inscriptionId) async {
    await _apiClient.delete('inscriptions/$inscriptionId');
  }

  Future<ProgressionSummary> fetchProgression(int inscriptionId) async {
    final data = await _apiClient.get('inscriptions/$inscriptionId/progression');
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse progression invalide.');
    }
    return ProgressionSummary.fromJson(data);
  }

  Future<LessonView> fetchLesson({
    required int inscriptionId,
    required int leconId,
  }) async {
    final data =
        await _apiClient.get('inscriptions/$inscriptionId/lecons/$leconId');
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse leçon invalide.');
    }
    return LessonView.fromJson(data);
  }

  Future<LessonView> completeLesson({
    required int inscriptionId,
    required int leconId,
  }) async {
    final data = await _apiClient
        .post('inscriptions/$inscriptionId/lecons/$leconId/completer');
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse complétion invalide.');
    }
    return LessonView.fromJson(data);
  }

  Future<CommentaireItem> addComment({
    required int inscriptionId,
    required String texte,
    int? moduleId,
    int? leconId,
  }) async {
    final data = await _apiClient.post(
      'inscriptions/$inscriptionId/commentaires',
      {
        'texte': texte.trim(),
        'module_id': moduleId,
        'lecon_id': leconId,
      },
    );
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse commentaire invalide.');
    }
    return CommentaireItem.fromJson(data);
  }

  Future<CommentaireItem> updateComment({
    required int commentaireId,
    required String texte,
  }) async {
    final data = await _apiClient.patch(
      'commentaires/$commentaireId',
      {'texte': texte.trim()},
    );
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Réponse commentaire invalide.');
    }
    return CommentaireItem.fromJson(data);
  }

  Future<void> setNote({
    required int inscriptionId,
    required int note,
  }) async {
    await _apiClient.put(
      'inscriptions/$inscriptionId/note',
      {'note': note},
    );
  }
}
