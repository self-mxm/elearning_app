import 'package:elearning_app/features/mon_apprentissage/models/apprentissage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('MyLearningData.fromJson parse objectif et inscriptions', () {
    final data = MyLearningData.fromJson({
      'objectif_jour': {'lecons_aujourd_hui': 3, 'objectif': 5},
      'inscriptions': [
        {
          'id': 7,
          'cours_id': 10,
          'titre': 'Flutter',
          'statut': 'en_cours',
          'progression_pct': 50,
          'lecons_terminees': 2,
          'lecons_totales': 4,
          'lecon_reprise': {
            'id': 12,
            'module_id': 1,
            'module_titre': 'Module 1',
            'module_ordre': 1,
            'titre': 'Riverpod',
            'type_contenu': 'lecture',
            'ordre': 3,
            'terminee': false,
          },
        },
      ],
    });

    expect(data.objectifJour.ratio, 0.6);
    expect(data.inscriptions.single.statut, 'en_cours');
    expect(data.inscriptions.single.leconReprise?.titre, 'Riverpod');
  });

  test('LessonView.fromJson parse la lecon et la progression', () {
    final view = LessonView.fromJson({
      'lecon': {
        'id': 12,
        'module_id': 1,
        'module_titre': 'Module 1',
        'module_ordre': 1,
        'titre': 'Riverpod',
        'contenu': 'Contenu',
        'type_contenu': 'lecture',
        'ordre': 3,
        'terminee': true,
      },
      'progression': {
        'inscription_id': 7,
        'cours_id': 10,
        'statut': 'en_cours',
        'lecons_terminees': 3,
        'lecons_totales': 4,
        'progression_pct': 75,
        'modules': [],
      },
      'objectif_jour': {'lecons_aujourd_hui': 4, 'objectif': 5},
    });

    expect(view.lecon.terminee, isTrue);
    expect(view.progression.progressionPct, 75);
    expect(view.objectifJour.leconsAujourdhui, 4);
  });
}
