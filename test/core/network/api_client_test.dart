import 'dart:convert';

import 'package:elearning_app/core/network/api_client.dart';
import 'package:elearning_app/core/network/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ApiClient _client(MockClient mock, {String? token, Duration? timeout}) {
  return ApiClient(
    httpClient: mock,
    baseUrl: 'http://localhost:8000/api/v1',
    tokenReader: () async => token,
    timeout: timeout,
  );
}

void main() {
  group('ApiClient succès', () {
    test('get renvoie la valeur de data', () async {
      final mock = MockClient((request) async {
        expect(request.method, 'GET');
        expect(
          request.url.toString(),
          'http://localhost:8000/api/v1/cours',
        );
        return http.Response(jsonEncode({'data': {'id': 1}}), 200);
      });

      final result = await _client(mock).get('cours');

      expect(result, {'id': 1});
    });

    test('post envoie le corps JSON et le Content-Type', () async {
      final mock = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['Content-Type'], startsWith('application/json'));
        expect(jsonDecode(request.body), {'email': 'a@b.fr'});
        return http.Response(
          jsonEncode({'data': {'id': 2}}),
          201,
        );
      });

      final result = await _client(mock).post(
        '/connexion',
        {'email': 'a@b.fr'},
      );

      expect(result, {'id': 2});
    });

    test('ajoute le jeton si present', () async {
      String? authorization;
      final mock = MockClient((request) async {
        authorization = request.headers['Authorization'];
        return http.Response(jsonEncode({'data': null}), 200);
      });

      await _client(mock, token: 'jeton123').get('moi');

      expect(authorization, 'Bearer jeton123');
    });

    test('sans jeton, pas d en-tete Authorization', () async {
      var hasHeader = true;
      final mock = MockClient((request) async {
        hasHeader = request.headers.containsKey('Authorization');
        return http.Response(jsonEncode({'data': null}), 200);
      });

      await _client(mock).get('catalogue');

      expect(hasHeader, isFalse);
    });

    test('200 sans data renvoie null', () async {
      final mock = MockClient(
        (request) async => http.Response('{}', 200),
      );

      expect(await _client(mock).get('cours'), isNull);
    });
  });

  group('ApiClient erreurs', () {
    test('422 leve ApiException avec les erreurs par champ', () async {
      final mock = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'message': 'Données invalides.',
            'errors': {
              'email': ['Email déjà utilisé.'],
            },
          }),
          422,
        );
      });

      try {
        await _client(mock).post('inscription', {'email': 'a@b.fr'});
        fail('ApiException attendue');
      } on ApiException catch (error) {
        expect(error.statusCode, 422);
        expect(error.message, 'Données invalides.');
        expect(error.errors, {
          'email': ['Email déjà utilisé.'],
        });
      }
    });

    test('404 avec corps vide leve ApiException et message generique',
        () async {
      final mock = MockClient(
        (request) async => http.Response('', 404),
      );

      try {
        await _client(mock).get('cours/999');
        fail('ApiException attendue');
      } on ApiException catch (error) {
        expect(error.statusCode, 404);
        expect(error.message, 'Une erreur est survenue.');
        expect(error.errors, isEmpty);
      }
    });

    test('une erreur reseau leve NetworkException', () async {
      final mock = MockClient((request) async {
        throw http.ClientException('hors ligne');
      });

      await expectLater(
        _client(mock).get('cours'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('un delai depasse leve NetworkException', () async {
      final mock = MockClient((request) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{}', 200);
      });

      await expectLater(
        _client(mock, timeout: const Duration(milliseconds: 10)).get('cours'),
        throwsA(isA<NetworkException>()),
      );
    });
  });
}
