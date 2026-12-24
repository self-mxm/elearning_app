import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/instructeur_repository.dart';
import '../models/instructeur.dart';

final instructeurRepositoryProvider = Provider<InstructeurRepository>((ref) {
  return InstructeurRepository(apiClient: ref.watch(apiClientProvider));
});

/// Les erreurs de l'espace instructeur sont affichées immédiatement, avec un
/// bouton « Réessayer » manuel : pas de nouvelle tentative automatique.
Duration? _noRetry(int retryCount, Object error) => null;

final instructeurProfilProvider = FutureProvider<InstructeurProfil>(
  (ref) async => ref.watch(instructeurRepositoryProvider).fetchProfil(),
  retry: _noRetry,
);

final instructeurCoursProvider = FutureProvider<List<InstructeurCours>>(
  (ref) async => ref.watch(instructeurRepositoryProvider).fetchCours(),
  retry: _noRetry,
);

final instructeurCoursDetailProvider =
    FutureProvider.family<InstructeurCours, int>(
  (ref, coursId) async =>
      ref.watch(instructeurRepositoryProvider).fetchCoursDetail(coursId),
  retry: _noRetry,
);

final instructeurStatistiquesProvider =
    FutureProvider<List<StatistiquesCours>>(
  (ref) async => ref.watch(instructeurRepositoryProvider).fetchStatistiques(),
  retry: _noRetry,
);

/// Actions d'écriture de l'espace instructeur et invalidation des données.
final instructeurActionsProvider = Provider<InstructeurActions>((ref) {
  return InstructeurActions(ref);
});

class InstructeurActions {
  InstructeurActions(this._ref);

  final Ref _ref;

  InstructeurRepository get _repository =>
      _ref.read(instructeurRepositoryProvider);

  Future<InstructeurProfil> activerProfil({
    String? nom,
    String? photo,
    String? bio,
  }) async {
    final profil = await _repository.activerProfil(
      nom: nom,
      photo: photo,
      bio: bio,
    );
    _ref.invalidate(instructeurProfilProvider);
    _ref.invalidate(authControllerProvider);
    return profil;
  }

  Future<InstructeurProfil> modifierProfil({
    required String nom,
    String? photo,
    String? bio,
  }) async {
    final profil = await _repository.modifierProfil(
      nom: nom,
      photo: photo,
      bio: bio,
    );
    _ref.invalidate(instructeurProfilProvider);
    return profil;
  }

  Future<InstructeurCours> creerCours(CoursSaisie saisie) async {
    final cours = await _repository.creerCours(saisie);
    _ref.invalidate(instructeurCoursProvider);
    _ref.invalidate(instructeurStatistiquesProvider);
    return cours;
  }

  Future<InstructeurCours> modifierCours(
    int coursId,
    CoursSaisie saisie,
  ) async {
    final cours = await _repository.modifierCours(coursId, saisie);
    _invalidateCours(coursId);
    return cours;
  }

  Future<InstructeurCours> publierCours(int coursId) async {
    final cours = await _repository.publierCours(coursId);
    _invalidateCours(coursId);
    return cours;
  }

  Future<String> demanderRetrait(int coursId) async {
    final statut = await _repository.demanderRetrait(coursId);
    _invalidateCours(coursId);
    return statut;
  }

  void _invalidateCours(int coursId) {
    _ref.invalidate(instructeurCoursDetailProvider(coursId));
    _ref.invalidate(instructeurCoursProvider);
    _ref.invalidate(instructeurStatistiquesProvider);
  }
}
