import 'package:elearning_app/features/catalogue/data/catalogue_repository.dart';
import 'package:elearning_app/features/catalogue/models/cours.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CatalogueFilters construit la query string', () {
    const empty = CatalogueFilters();
    expect(empty.toQueryString(), '');

    const filtered = CatalogueFilters(
      q: 'flutter',
      langue: 'fr',
      niveau: 'debutant',
      dureeMax: 300,
    );
    expect(
      filtered.toQueryString(),
      '?q=flutter&langue=fr&niveau=debutant&duree_max=300',
    );
  });

  test('CoursDetail.fromJson parse modules, instructeurs retires et avis', () {
    final detail = CoursDetail.fromJson({
      'id': 10,
      'titre': 'Design Systems',
      'description': 'Tokens et composants.',
      'langue': 'fr',
      'niveau': 'intermediaire',
      'duree_estimee_min': 125,
      'tags': ['ui'],
      'editeur': {'id': 1, 'type': 'independant', 'nom': 'Camille'},
      'instructeurs': [
        {'id': 2, 'nom': 'Marc', 'role': 'instructeur', 'retire': true},
      ],
      'nb_modules_actifs': 1,
      'nb_lecons_actives': 1,
      'note_moyenne': 4.8,
      'nb_avis': 12,
      'modules': [
        {
          'id': 3,
          'titre': 'Bases',
          'ordre': 1,
          'lecons': [
            {'id': 4, 'titre': 'Intro', 'type_contenu': 'video', 'ordre': 1},
          ],
        },
      ],
      'commentaires': [
        {
          'id': 5,
          'auteur_nom': 'Léa',
          'cible_type': 'cours',
          'texte': 'Clair et utile.',
        },
      ],
    });

    expect(detail.summary.dureeLabel, '1 leçon · 2h 5min');
    expect(detail.summary.ratingLabel, '4,8 ★');
    expect(detail.summary.instructeurs.single.retire, isTrue);
    expect(detail.modules.single.lecons.single.typeContenu, 'video');
    expect(detail.commentaires.single.auteurNom, 'Léa');
  });
}
