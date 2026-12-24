import 'dart:convert';

import 'package:elearning_app/core/network/api_client.dart';
import 'package:elearning_app/core/network/api_exception.dart';
import 'package:elearning_app/features/auth/providers/auth_providers.dart';
import 'package:elearning_app/features/instructeur/data/instructeur_repository.dart';
import 'package:elearning_app/features/instructeur/models/instructeur.dart';
import 'package:elearning_app/features/instructeur/providers/instructeur_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _profileJson({
  String nom = 'Camille Laurent',
  String? photo,
  String? bio,
}) {
  return {
    'id': 2,
    'nom': nom,
    'photo': photo,
    'bio': bio,
    'type_profil': 'independant',
    'cree_le': '2026-12-24T10:00:00Z',
    'retire_le': null,
  };
}

Map<String, dynamic> _courseJson({
  int id = 12,
  String titre = 'Design Systems Mobiles',
  String description = 'Tokens et composants.',
  String statut = 'brouillon',
}) {
  return {
    'id': id,
    'editeur_id': 3,
    'titre': titre,
    'description': description,
    'statut': statut,
    'langue': 'fr',
    'niveau': 'intermediaire',
    'duree_estimee_min': 125,
    'miniature': null,
    'tags': ['design', 'mobile'],
    'publie_le': statut == 'publie' ? '2026-12-24T11:00:00Z' : null,
    'retire_le': null,
  };
}

Map<String, dynamic> _statsJson({
  int coursId = 12,
  int inscriptions = 10,
  double completion = 50,
  double progression = 40,
  double? note = 4,
  int avis = 2,
  int commentaires = 3,
}) {
  return {
    'cours_id': coursId,
    'titre': 'Cours $coursId',
    'inscriptions_actives': inscriptions,
    'taux_completion_pourcent': completion,
    'taux_abandon_pourcent': null,
    'progression_moyenne_pourcent': progression,
    'note_moyenne': note,
    'nb_avis': avis,
    'nb_commentaires': commentaires,
  };
}

ProviderContainer _container(MockClient mock) {
  final apiClient = ApiClient(
    httpClient: mock,
    baseUrl: 'http://localhost:8000/api/v1',
  );
  return ProviderContainer(
    overrides: [apiClientProvider.overrideWithValue(apiClient)],
  );
}

void main() {
  group('Modèles instructeur', () {
    test('parse le profil et calcule les initiales', () {
      final profil = InstructeurProfil.fromJson(
        _profileJson(photo: 'https://example.test/p.jpg', bio: 'Bio'),
      );

      expect(profil.id, 2);
      expect(profil.nom, 'Camille Laurent');
      expect(profil.photo, 'https://example.test/p.jpg');
      expect(profil.bio, 'Bio');
      expect(profil.typeProfil, 'independant');
      expect(profil.initiales, 'CL');
    });

    test('rejette un profil sans nom', () {
      expect(
        () => InstructeurProfil.fromJson({'id': 2, 'type_profil': 'independant'}),
        throwsFormatException,
      );
    });

    test('parse un cours et construit ses libellés', () {
      final cours = InstructeurCours.fromJson(_courseJson());

      expect(cours.id, 12);
      expect(cours.editeurId, 3);
      expect(cours.estBrouillon, isTrue);
      expect(cours.estPublie, isFalse);
      expect(cours.tags, ['design', 'mobile']);
      expect(cours.dureeLabel, '2 h 5 min');
      expect(cours.metaLabel, 'fr · intermediaire · 2 h 5 min');
    });

    test('CoursSaisie convertit les champs vides en null', () {
      const saisie = CoursSaisie(
        titre: '  Titre  ',
        description: ' Description ',
        langue: '  ',
        tags: ['ui'],
      );

      expect(saisie.toJson(), {
        'titre': 'Titre',
        'description': 'Description',
        'langue': null,
        'niveau': null,
        'duree_estimee_min': null,
        'miniature': null,
        'tags': ['ui'],
      });
    });

    test('parse les statistiques et calcule les totaux pondérés', () {
      final lignes = [
        StatistiquesCours.fromJson(
          _statsJson(
            coursId: 12,
            inscriptions: 10,
            completion: 50,
            progression: 40,
            note: 4,
            avis: 2,
            commentaires: 3,
          ),
        ),
        StatistiquesCours.fromJson(
          _statsJson(
            coursId: 13,
            inscriptions: 30,
            completion: 100,
            progression: 60,
            note: 5,
            avis: 1,
            commentaires: 4,
          ),
        ),
      ];

      final global = StatistiquesGlobales.fromList(lignes);

      expect(global.inscriptionsActives, 40);
      expect(global.tauxCompletionPourcent, closeTo(87.5, 0.001));
      expect(global.progressionMoyennePourcent, closeTo(55, 0.001));
      expect(global.noteMoyenne, closeTo(13 / 3, 0.001));
      expect(global.nbAvis, 3);
      expect(global.nbCommentaires, 7);
      expect(lignes.first.tauxAbandonPourcent, isNull);
    });

    test('statistiques globales vides', () {
      final global = StatistiquesGlobales.fromList(const []);

      expect(global.inscriptionsActives, 0);
      expect(global.tauxCompletionPourcent, 0);
      expect(global.progressionMoyennePourcent, 0);
      expect(global.noteMoyenne, isNull);
      expect(global.nbAvis, 0);
      expect(global.nbCommentaires, 0);
    });
  });

  group('InstructeurRepository', () {
    test('appelle les bonnes routes et méthodes', () async {
      final requests = <String>[];
      final bodies = <String, Object?>{};

      final mock = MockClient((request) async {
        final key = '${request.method} ${request.url.path}';
        requests.add(key);
        if (request.body.isNotEmpty) {
          bodies[key] = jsonDecode(request.body);
        }

        Object? data;
        if (key == 'GET /api/v1/instructeur/profil') {
          data = _profileJson();
        } else if (key == 'POST /api/v1/instructeur/profil') {
          data = _profileJson(nom: 'Camille');
        } else if (key == 'PATCH /api/v1/instructeur/profil') {
          data = _profileJson(bio: 'Bio');
        } else if (key == 'GET /api/v1/instructeur/cours') {
          data = [_courseJson()];
        } else if (key == 'POST /api/v1/instructeur/cours') {
          data = _courseJson(id: 12);
        } else if (key == 'GET /api/v1/instructeur/cours/12') {
          data = _courseJson();
        } else if (key == 'PATCH /api/v1/instructeur/cours/12') {
          data = _courseJson(titre: 'Modifié');
        } else if (key == 'POST /api/v1/instructeur/cours/12/publier') {
          data = _courseJson(statut: 'publie');
        } else if (key == 'POST /api/v1/instructeur/cours/12/retirer') {
          data = {'cours_id': 12, 'statut': 'retrait_demande'};
        } else if (key == 'GET /api/v1/instructeur/statistiques') {
          data = [_statsJson()];
        } else {
          return http.Response(
            jsonEncode({'message': 'Introuvable.', 'errors': {}}),
            404,
          );
        }
        return http.Response(jsonEncode({'data': data}), 200);
      });

      final repository = InstructeurRepository(
        apiClient: ApiClient(
          httpClient: mock,
          baseUrl: 'http://localhost:8000/api/v1',
        ),
      );

      expect((await repository.fetchProfil()).nom, 'Camille Laurent');
      expect(
        (await repository.activerProfil(nom: 'Camille')).nom,
        'Camille',
      );
      expect(
        (await repository.modifierProfil(
          nom: 'Camille Laurent',
          photo: '',
          bio: 'Bio',
        ))
            .bio,
        'Bio',
      );
      expect((await repository.fetchCours()).single.id, 12);
      expect(
        (await repository.creerCours(
          const CoursSaisie(titre: 'Nouveau', description: 'Desc'),
        ))
            .id,
        12,
      );
      expect((await repository.fetchCoursDetail(12)).titre,
          'Design Systems Mobiles');
      expect(
        (await repository.modifierCours(
          12,
          const CoursSaisie(titre: 'Modifié', description: 'Desc'),
        ))
            .titre,
        'Modifié',
      );
      expect((await repository.publierCours(12)).estPublie, isTrue);
      expect(await repository.demanderRetrait(12), 'retrait_demande');
      expect((await repository.fetchStatistiques()).single.coursId, 12);

      expect(requests, [
        'GET /api/v1/instructeur/profil',
        'POST /api/v1/instructeur/profil',
        'PATCH /api/v1/instructeur/profil',
        'GET /api/v1/instructeur/cours',
        'POST /api/v1/instructeur/cours',
        'GET /api/v1/instructeur/cours/12',
        'PATCH /api/v1/instructeur/cours/12',
        'POST /api/v1/instructeur/cours/12/publier',
        'POST /api/v1/instructeur/cours/12/retirer',
        'GET /api/v1/instructeur/statistiques',
      ]);
      expect(
        bodies['POST /api/v1/instructeur/profil'],
        {'nom': 'Camille'},
      );
      expect(bodies['PATCH /api/v1/instructeur/profil'], {
        'nom': 'Camille Laurent',
        'photo': null,
        'bio': 'Bio',
      });
      expect(
        bodies['POST /api/v1/instructeur/cours'],
        containsPair('titre', 'Nouveau'),
      );
      expect(
        bodies['PATCH /api/v1/instructeur/cours/12'],
        containsPair('titre', 'Modifié'),
      );
    });
  });

  group('Providers et actions instructeur', () {
    test('profil, cours vide et statistiques se chargent', () async {
      final mock = MockClient((request) async {
        if (request.url.path == '/api/v1/instructeur/profil') {
          return http.Response(
            jsonEncode({'data': _profileJson()}),
            200,
          );
        }
        if (request.url.path == '/api/v1/instructeur/cours') {
          return http.Response(jsonEncode({'data': []}), 200);
        }
        if (request.url.path == '/api/v1/instructeur/statistiques') {
          return http.Response(jsonEncode({'data': [_statsJson()]}), 200);
        }
        return http.Response('{}', 404);
      });
      final container = _container(mock);
      addTearDown(container.dispose);

      final profil = await container.read(instructeurProfilProvider.future);
      final cours = await container.read(instructeurCoursProvider.future);
      final stats =
          await container.read(instructeurStatistiquesProvider.future);

      expect(profil.nom, 'Camille Laurent');
      expect(cours, isEmpty);
      expect(stats.single.inscriptionsActives, 10);
    });

    test('un profil absent renvoie une ApiException 404', () async {
      final mock = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Introuvable.', 'errors': {}}),
          404,
        );
      });
      final container = _container(mock);
      addTearDown(container.dispose);

      await expectLater(
        container.read(instructeurProfilProvider.future),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404),
        ),
      );
    });

    test('un administrateur d’organisation reçoit 403', () async {
      final mock = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Accès refusé.', 'errors': {}}),
          403,
        );
      });
      final container = _container(mock);
      addTearDown(container.dispose);

      await expectLater(
        container.read(instructeurProfilProvider.future),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 403),
        ),
      );
    });

    test('activerProfil invalide le profil et recharge les données', () async {
      var activated = false;
      final mock = MockClient((request) async {
        if (request.method == 'GET' &&
            request.url.path == '/api/v1/instructeur/profil') {
          if (!activated) {
            return http.Response(
              jsonEncode({'message': 'Introuvable.', 'errors': {}}),
              404,
            );
          }
          return http.Response(
            jsonEncode({'data': _profileJson()}),
            200,
          );
        }
        if (request.method == 'POST' &&
            request.url.path == '/api/v1/instructeur/profil') {
          activated = true;
          return http.Response(
            jsonEncode({'data': _profileJson()}),
            201,
          );
        }
        return http.Response('{}', 404);
      });
      final container = _container(mock);
      addTearDown(container.dispose);

      await expectLater(
        container.read(instructeurProfilProvider.future),
        throwsA(isA<ApiException>()),
      );

      final profil =
          await container.read(instructeurActionsProvider).activerProfil();
      final recharge = await container.read(instructeurProfilProvider.future);

      expect(profil.nom, 'Camille Laurent');
      expect(recharge.id, 2);
    });

    test('creerCours invalide la liste des cours', () async {
      var created = false;
      final mock = MockClient((request) async {
        if (request.method == 'GET' &&
            request.url.path == '/api/v1/instructeur/cours') {
          return http.Response(
            jsonEncode({
              'data': created ? [_courseJson()] : [],
            }),
            200,
          );
        }
        if (request.method == 'POST' &&
            request.url.path == '/api/v1/instructeur/cours') {
          created = true;
          return http.Response(
            jsonEncode({'data': _courseJson()}),
            201,
          );
        }
        if (request.method == 'GET' &&
            request.url.path == '/api/v1/instructeur/statistiques') {
          return http.Response(jsonEncode({'data': []}), 200);
        }
        return http.Response('{}', 404);
      });
      final container = _container(mock);
      addTearDown(container.dispose);

      expect(await container.read(instructeurCoursProvider.future), isEmpty);

      await container.read(instructeurActionsProvider).creerCours(
            const CoursSaisie(titre: 'Nouveau', description: 'Desc'),
          );
      final liste = await container.read(instructeurCoursProvider.future);

      expect(liste.single.titre, 'Design Systems Mobiles');
    });
  });
}
