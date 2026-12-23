import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_repository.dart';
import '../models/utilisateur.dart';

/// Stockage sécurisé du jeton Sanctum.
final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

/// Client HTTP unique configuré avec le lecteur de jeton.
final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return ApiClient(tokenReader: tokenStorage.read);
});

/// Repository d'authentification.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiClient: ref.watch(apiClientProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

/// État global de la session utilisateur (`null` = non connecté).
final authControllerProvider =
    AsyncNotifierProvider<AuthController, Utilisateur?>(AuthController.new);

class AuthController extends AsyncNotifier<Utilisateur?> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  Future<Utilisateur?> build() async {
    final token = await _repository.readStoredToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    try {
      return await _repository.me();
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _repository.clearToken();
        return null;
      }
      rethrow;
    }
  }

  Future<void> login({
    required String email,
    required String motDePasse,
  }) async {
    state = const AsyncLoading();
    try {
      final user = await _repository.login(email: email, motDePasse: motDePasse);
      state = AsyncData(user);
    } catch (_) {
      state = const AsyncData(null);
      rethrow;
    }
  }

  Future<void> register({
    required String nom,
    required String email,
    required String motDePasse,
  }) async {
    state = const AsyncLoading();
    try {
      final user = await _repository.register(
        nom: nom,
        email: email,
        motDePasse: motDePasse,
      );
      state = AsyncData(user);
    } catch (_) {
      state = const AsyncData(null);
      rethrow;
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final token = await _repository.readStoredToken();
      if (token == null || token.isEmpty) {
        return null;
      }
      try {
        return await _repository.me();
      } on ApiException catch (error) {
        if (error.statusCode == 401) {
          await _repository.clearToken();
          return null;
        }
        rethrow;
      }
    });
  }

  Future<void> updateObjectif(int? objectif) async {
    try {
      final user = await _repository.updateProfile(
        objectifQuotidienLecons: objectif,
        updateObjectif: true,
      );
      state = AsyncData(user);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await handleUnauthorized();
      }
      rethrow;
    }
  }

  Future<void> updateNom(String nom) async {
    try {
      final user = await _repository.updateProfile(nom: nom);
      state = AsyncData(user);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await handleUnauthorized();
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } on ApiException {
      // Le jeton local est déjà effacé dans le finally du repository.
    } on NetworkException {
      // Même hors ligne, la déconnexion locale est effective.
    } finally {
      state = const AsyncData(null);
    }
  }

  /// Efface la session locale sur réponse `401` (décision Q1 / Q5 de 02).
  Future<void> handleUnauthorized() async {
    await _repository.clearToken();
    state = const AsyncData(null);
  }
}
