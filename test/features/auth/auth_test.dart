import 'dart:convert';

import 'package:elearning_app/core/network/api_client.dart';
import 'package:elearning_app/core/network/api_exception.dart';
import 'package:elearning_app/core/storage/token_storage.dart';
import 'package:elearning_app/features/auth/models/utilisateur.dart';
import 'package:elearning_app/features/auth/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _MemoryStore implements SecureKeyValueStore {
  final Map<String, String> _values = {};

  @override
  Future<void> delete({required String key}) async {
    _values.remove(key);
  }

  @override
  Future<String?> read({required String key}) async => _values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    _values[key] = value;
  }
}

Map<String, dynamic> _userJson({
  int id = 1,
  String nom = 'Léa Moreau',
  String email = 'lea@univ.fr',
  int? objectif = 5,
  String role = 'apprenant',
}) {
  return {
    'id': id,
    'nom': nom,
    'email': email,
    'objectif_quotidien_lecons': objectif,
    'fuseau_horaire': null,
    'cree_le': '2026-12-23T15:00:00Z',
    'role': role,
  };
}

ProviderContainer _container(MockClient mock, _MemoryStore store) {
  final tokenStorage = TokenStorage(store: store);
  final apiClient = ApiClient(
    httpClient: mock,
    baseUrl: 'http://localhost:8000/api/v1',
    tokenReader: tokenStorage.read,
  );
  return ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(tokenStorage),
      apiClientProvider.overrideWithValue(apiClient),
    ],
  );
}

void main() {
  group('Utilisateur / AuthSession JSON', () {
    test('parse un utilisateur complet et ses initiales', () {
      final user = Utilisateur.fromJson(
        _userJson(role: 'instructeur_independant'),
      );

      expect(user.id, 1);
      expect(user.nom, 'Léa Moreau');
      expect(user.email, 'lea@univ.fr');
      expect(user.objectifQuotidienLecons, 5);
      expect(user.fuseauHoraire, isNull);
      expect(user.role, UtilisateurRole.instructeurIndependant);
      expect(user.initiales, 'LM');
    });

    test('parse un utilisateur avec champs optionnels null', () {
      final user = Utilisateur.fromJson(
        _userJson(nom: 'Sam', objectif: null, role: 'inconnu'),
      );

      expect(user.objectifQuotidienLecons, isNull);
      expect(user.role, UtilisateurRole.apprenant);
      expect(user.initiales, 'S');
    });

    test('parse une session auth valide', () {
      final session = AuthSession.fromJson({
        'token': 'abc123',
        'utilisateur': _userJson(),
      });

      expect(session.token, 'abc123');
      expect(session.utilisateur.email, 'lea@univ.fr');
    });

    test('rejette une session sans token', () {
      expect(
        () => AuthSession.fromJson({'token': '', 'utilisateur': _userJson()}),
        throwsFormatException,
      );
    });
  });

  group('AuthController', () {
    test('sans jeton stocke, build renvoie null sans appel reseau', () async {
      var called = false;
      final mock = MockClient((request) async {
        called = true;
        return http.Response('{}', 200);
      });
      final container = _container(mock, _MemoryStore());
      addTearDown(container.dispose);

      final user = await container.read(authControllerProvider.future);

      expect(user, isNull);
      expect(called, isFalse);
    });

    test('login stocke le jeton et met a jour l utilisateur', () async {
      final store = _MemoryStore();
      final mock = MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/login');
        return http.Response(
          jsonEncode({
            'data': {
              'token': 'tok-login',
              'utilisateur': _userJson(),
            },
          }),
          200,
        );
      });
      final container = _container(mock, store);
      addTearDown(container.dispose);

      await container.read(authControllerProvider.future);
      await container
          .read(authControllerProvider.notifier)
          .login(email: 'lea@univ.fr', motDePasse: 'secret123');

      expect(await store.read(key: TokenStorage.storageKey), 'tok-login');
      expect(
        container.read(authControllerProvider).value?.email,
        'lea@univ.fr',
      );
    });

    test('build efface le jeton sur 401 et renvoie null', () async {
      final store = _MemoryStore();
      await store.write(key: TokenStorage.storageKey, value: 'expired');

      final mock = MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer expired');
        return http.Response(
          jsonEncode({'message': 'Non authentifié.', 'errors': {}}),
          401,
        );
      });
      final container = _container(mock, store);
      addTearDown(container.dispose);

      final user = await container.read(authControllerProvider.future);

      expect(user, isNull);
      expect(await store.read(key: TokenStorage.storageKey), isNull);
    });

    test('login en 422 leve ApiException et reste deconnecte', () async {
      final mock = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'message': 'Données invalides.',
            'errors': {
              'email': ['Email invalide.'],
            },
          }),
          422,
        );
      });
      final container = _container(mock, _MemoryStore());
      addTearDown(container.dispose);

      await container.read(authControllerProvider.future);
      await expectLater(
        container
            .read(authControllerProvider.notifier)
            .login(email: 'x', motDePasse: 'y'),
        throwsA(isA<ApiException>()),
      );
      expect(container.read(authControllerProvider).value, isNull);
    });

    test('updateObjectif met a jour l utilisateur via PATCH', () async {
      final store = _MemoryStore();
      await store.write(key: TokenStorage.storageKey, value: 'tok');

      final mock = MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(jsonEncode({'data': _userJson(objectif: 3)}), 200);
        }
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/v1/auth/me');
        expect(jsonDecode(request.body), {'objectif_quotidien_lecons': 8});
        return http.Response(jsonEncode({'data': _userJson(objectif: 8)}), 200);
      });
      final container = _container(mock, store);
      addTearDown(container.dispose);

      await container.read(authControllerProvider.future);
      await container.read(authControllerProvider.notifier).updateObjectif(8);

      expect(
        container.read(authControllerProvider).value?.objectifQuotidienLecons,
        8,
      );
    });

    test('logout revoque cote API et efface le jeton', () async {
      final store = _MemoryStore();
      await store.write(key: TokenStorage.storageKey, value: 'tok');
      var loggedOut = false;

      final mock = MockClient((request) async {
        if (request.url.path == '/api/v1/auth/me') {
          return http.Response(jsonEncode({'data': _userJson()}), 200);
        }
        expect(request.url.path, '/api/v1/auth/logout');
        loggedOut = true;
        return http.Response(jsonEncode({'data': null}), 200);
      });
      final container = _container(mock, store);
      addTearDown(container.dispose);

      await container.read(authControllerProvider.future);
      await container.read(authControllerProvider.notifier).logout();

      expect(loggedOut, isTrue);
      expect(await store.read(key: TokenStorage.storageKey), isNull);
      expect(container.read(authControllerProvider).value, isNull);
    });
  });
}
