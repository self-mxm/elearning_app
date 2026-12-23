/// Objectif journalier global de l'apprenant (leçons / jour, UTC).
class ObjectifJour {
  const ObjectifJour({required this.leconsAujourdhui, this.objectif});

  factory ObjectifJour.fromJson(Map<String, dynamic> json) {
    return ObjectifJour(
      leconsAujourdhui: json['lecons_aujourd_hui'] is int
          ? json['lecons_aujourd_hui'] as int
          : 0,
      objectif: json['objectif'] is int ? json['objectif'] as int : null,
    );
  }

  final int leconsAujourdhui;
  final int? objectif;

  double get ratio {
    final target = objectif;
    if (target == null || target <= 0) {
      return 0;
    }
    final value = leconsAujourdhui / target;
    return value.clamp(0, 1);
  }
}

/// Référence à une leçon active (reprise ou suivante).
class LeconRef {
  const LeconRef({
    required this.id,
    required this.moduleId,
    required this.moduleTitre,
    required this.moduleOrdre,
    required this.titre,
    required this.typeContenu,
    required this.ordre,
    required this.terminee,
    this.contenu,
  });

  factory LeconRef.fromJson(Map<String, dynamic> json) {
    return LeconRef(
      id: json['id'] is int ? json['id'] as int : 0,
      moduleId: json['module_id'] is int ? json['module_id'] as int : 0,
      moduleTitre:
          json['module_titre'] is String ? json['module_titre'] as String : '',
      moduleOrdre:
          json['module_ordre'] is int ? json['module_ordre'] as int : 0,
      titre: json['titre'] is String ? json['titre'] as String : '',
      contenu: json['contenu'] is String ? json['contenu'] as String : null,
      typeContenu: json['type_contenu'] is String
          ? json['type_contenu'] as String
          : 'lecture',
      ordre: json['ordre'] is int ? json['ordre'] as int : 0,
      terminee: json['terminee'] == true,
    );
  }

  final int id;
  final int moduleId;
  final String moduleTitre;
  final int moduleOrdre;
  final String titre;
  final String? contenu;
  final String typeContenu;
  final int ordre;
  final bool terminee;
}

/// Élément de « Mon apprentissage ».
class InscriptionItem {
  const InscriptionItem({
    required this.id,
    required this.coursId,
    required this.titre,
    required this.statut,
    required this.progressionPct,
    required this.leconsTerminees,
    required this.leconsTotales,
    this.leconReprise,
    this.note,
    this.retraitPrevuLe,
    this.retraitPermanent = false,
  });

  factory InscriptionItem.fromJson(Map<String, dynamic> json) {
    final rawReprise = json['lecon_reprise'];
    final rawRetrait = json['retrait_prevu_le'];
    return InscriptionItem(
      id: json['id'] is int ? json['id'] as int : 0,
      coursId: json['cours_id'] is int ? json['cours_id'] as int : 0,
      titre: json['titre'] is String ? json['titre'] as String : '',
      statut: json['statut'] is String ? json['statut'] as String : 'non_termine',
      progressionPct:
          json['progression_pct'] is int ? json['progression_pct'] as int : 0,
      leconsTerminees:
          json['lecons_terminees'] is int ? json['lecons_terminees'] as int : 0,
      leconsTotales:
          json['lecons_totales'] is int ? json['lecons_totales'] as int : 0,
      leconReprise: rawReprise is Map<String, dynamic>
          ? LeconRef.fromJson(rawReprise)
          : null,
      note: json['note'] is int ? json['note'] as int : null,
      retraitPrevuLe:
          rawRetrait is String ? DateTime.tryParse(rawRetrait) : null,
      retraitPermanent: json['retrait_permanent'] == true,
    );
  }

  final int id;
  final int coursId;
  final String titre;
  final String statut; // en_cours | termine | non_termine
  final int progressionPct;
  final int leconsTerminees;
  final int leconsTotales;
  final LeconRef? leconReprise;
  final int? note;
  final DateTime? retraitPrevuLe;
  final bool retraitPermanent;
}

/// Données complètes de « Mon apprentissage ».
class MyLearningData {
  const MyLearningData({
    required this.objectifJour,
    required this.inscriptions,
  });

  factory MyLearningData.fromJson(Map<String, dynamic> json) {
    final rawGoal = json['objectif_jour'];
    final rawItems = json['inscriptions'];
    return MyLearningData(
      objectifJour: rawGoal is Map<String, dynamic>
          ? ObjectifJour.fromJson(rawGoal)
          : const ObjectifJour(leconsAujourdhui: 0),
      inscriptions: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(InscriptionItem.fromJson)
              .toList(growable: false)
          : const [],
    );
  }

  final ObjectifJour objectifJour;
  final List<InscriptionItem> inscriptions;
}

/// Progression dérivée d'un module.
class ModuleProgress {
  const ModuleProgress({
    required this.id,
    required this.titre,
    required this.ordre,
    required this.leconsTerminees,
    required this.leconsTotales,
    required this.termine,
  });

  factory ModuleProgress.fromJson(Map<String, dynamic> json) {
    return ModuleProgress(
      id: json['id'] is int ? json['id'] as int : 0,
      titre: json['titre'] is String ? json['titre'] as String : '',
      ordre: json['ordre'] is int ? json['ordre'] as int : 0,
      leconsTerminees:
          json['lecons_terminees'] is int ? json['lecons_terminees'] as int : 0,
      leconsTotales:
          json['lecons_totales'] is int ? json['lecons_totales'] as int : 0,
      termine: json['termine'] == true,
    );
  }

  final int id;
  final String titre;
  final int ordre;
  final int leconsTerminees;
  final int leconsTotales;
  final bool termine;
}

/// Progression dérivée d'une inscription.
class ProgressionSummary {
  const ProgressionSummary({
    required this.inscriptionId,
    required this.coursId,
    required this.statut,
    required this.leconsTerminees,
    required this.leconsTotales,
    required this.progressionPct,
    required this.modules,
    this.leconReprise,
  });

  factory ProgressionSummary.fromJson(Map<String, dynamic> json) {
    final rawReprise = json['lecon_reprise'];
    final rawModules = json['modules'];
    return ProgressionSummary(
      inscriptionId:
          json['inscription_id'] is int ? json['inscription_id'] as int : 0,
      coursId: json['cours_id'] is int ? json['cours_id'] as int : 0,
      statut: json['statut'] is String ? json['statut'] as String : 'non_termine',
      leconsTerminees:
          json['lecons_terminees'] is int ? json['lecons_terminees'] as int : 0,
      leconsTotales:
          json['lecons_totales'] is int ? json['lecons_totales'] as int : 0,
      progressionPct:
          json['progression_pct'] is int ? json['progression_pct'] as int : 0,
      leconReprise: rawReprise is Map<String, dynamic>
          ? LeconRef.fromJson(rawReprise)
          : null,
      modules: rawModules is List
          ? rawModules
              .whereType<Map<String, dynamic>>()
              .map(ModuleProgress.fromJson)
              .toList(growable: false)
          : const [],
    );
  }

  final int inscriptionId;
  final int coursId;
  final String statut;
  final int leconsTerminees;
  final int leconsTotales;
  final int progressionPct;
  final LeconRef? leconReprise;
  final List<ModuleProgress> modules;
}

/// Vue complète du lecteur de leçon.
class LessonView {
  const LessonView({
    required this.lecon,
    required this.progression,
    required this.objectifJour,
  });

  factory LessonView.fromJson(Map<String, dynamic> json) {
    final rawLecon = json['lecon'];
    final rawProg = json['progression'];
    final rawGoal = json['objectif_jour'];
    if (rawLecon is! Map<String, dynamic> || rawProg is! Map<String, dynamic>) {
      throw const FormatException('Réponse leçon invalide.');
    }
    return LessonView(
      lecon: LeconRef.fromJson(rawLecon),
      progression: ProgressionSummary.fromJson(rawProg),
      objectifJour: rawGoal is Map<String, dynamic>
          ? ObjectifJour.fromJson(rawGoal)
          : const ObjectifJour(leconsAujourdhui: 0),
    );
  }

  final LeconRef lecon;
  final ProgressionSummary progression;
  final ObjectifJour objectifJour;
}
