import 'package:elearning_app/core/config/app_config.dart';
import 'package:elearning_app/core/network/api_envelope.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('extractData', () {
    test('renvoie la valeur de data', () {
      expect(extractData({'data': {'id': 1}}), {'id': 1});
    });

    test('renvoie null sans data, sur null ou sur une chaine', () {
      expect(extractData({'message': 'ok'}), isNull);
      expect(extractData(null), isNull);
      expect(extractData('texte'), isNull);
    });
  });

  group('ApiError.fromJson', () {
    test('lit le message et les erreurs par champ', () {
      final error = ApiError.fromJson({
        'message': 'Données invalides.',
        'errors': {
          'email': ['Email déjà utilisé.'],
        },
      });

      expect(error.message, 'Données invalides.');
      expect(error.errors, {
        'email': ['Email déjà utilisé.'],
      });
      expect(error.hasFieldErrors, isTrue);
    });

    test('sans message, renvoie le message générique', () {
      expect(ApiError.fromJson({}).message, 'Une erreur est survenue.');
      expect(ApiError.fromJson({'message': '  '}).message,
          'Une erreur est survenue.');
    });

    test('sans erreurs, ou avec une valeur qui n est pas une liste', () {
      final sansErreurs = ApiError.fromJson({'message': 'Erreur.'});
      expect(sansErreurs.errors, isEmpty);
      expect(sansErreurs.hasFieldErrors, isFalse);

      final erreurInvalide = ApiError.fromJson({
        'message': 'Erreur.',
        'errors': {'email': 'invalide'},
      });
      expect(erreurInvalide.errors, isEmpty);
    });
  });

  group('AppConfig', () {
    test('adresse de base par défaut avec /api/v1', () {
      expect(AppConfig.apiBaseUrl, contains('/api/v1'));
    });
  });
}
