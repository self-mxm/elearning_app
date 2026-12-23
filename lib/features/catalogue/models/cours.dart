/// Informations d'un éditeur (instructeur indépendant ou organisation).
class EditeurInfo {
  const EditeurInfo({required this.id, required this.type, required this.nom});

  factory EditeurInfo.fromJson(Map<String, dynamic> json) {
    return EditeurInfo(
      id: json['id'] is int ? json['id'] as int : 0,
      type: json['type'] is String ? json['type'] as String : '',
      nom: json['nom'] is String ? json['nom'] as String : '',
    );
  }

  final int id;
  final String type;
  final String nom;
}

/// Instructeur rattaché à un cours (inclut les instructeurs retirés).
class CoursInstructeurInfo {
  const CoursInstructeurInfo({
    required this.id,
    required this.nom,
    required this.role,
    required this.retire,
  });

  factory CoursInstructeurInfo.fromJson(Map<String, dynamic> json) {
    return CoursInstructeurInfo(
      id: json['id'] is int ? json['id'] as int : 0,
      nom: json['nom'] is String ? json['nom'] as String : '',
      role: json['role'] is String ? json['role'] as String : 'instructeur',
      retire: json['retire'] == true,
    );
  }

  final int id;
  final String nom;
  final String role;
  final bool retire;
}

/// Leçon active affichée dans le programme d'une fiche cours.
class LeconSummary {
  const LeconSummary({
    required this.id,
    required this.titre,
    required this.typeContenu,
    required this.ordre,
    this.retraitPrevuLe,
    this.retraitPermanent = false,
  });

  factory LeconSummary.fromJson(Map<String, dynamic> json) {
    final rawRetrait = json['retrait_prevu_le'];
    return LeconSummary(
      id: json['id'] is int ? json['id'] as int : 0,
      titre: json['titre'] is String ? json['titre'] as String : '',
      typeContenu: json['type_contenu'] is String
          ? json['type_contenu'] as String
          : 'lecture',
      ordre: json['ordre'] is int ? json['ordre'] as int : 0,
      retraitPrevuLe:
          rawRetrait is String ? DateTime.tryParse(rawRetrait) : null,
      retraitPermanent: json['retrait_permanent'] == true,
    );
  }

  final int id;
  final String titre;
  final String typeContenu;
  final int ordre;
  final DateTime? retraitPrevuLe;
  final bool retraitPermanent;
}

/// Module actif affiché dans le programme d'une fiche cours.
class ModuleSummary {
  const ModuleSummary({
    required this.id,
    required this.titre,
    required this.ordre,
    required this.lecons,
    this.retraitPrevuLe,
    this.retraitPermanent = false,
  });

  factory ModuleSummary.fromJson(Map<String, dynamic> json) {
    final rawLessons = json['lecons'];
    final lecons = rawLessons is List
        ? rawLessons
            .whereType<Map<String, dynamic>>()
            .map(LeconSummary.fromJson)
            .toList(growable: false)
        : const <LeconSummary>[];
    final rawRetrait = json['retrait_prevu_le'];
    return ModuleSummary(
      id: json['id'] is int ? json['id'] as int : 0,
      titre: json['titre'] is String ? json['titre'] as String : '',
      ordre: json['ordre'] is int ? json['ordre'] as int : 0,
      lecons: lecons,
      retraitPrevuLe:
          rawRetrait is String ? DateTime.tryParse(rawRetrait) : null,
      retraitPermanent: json['retrait_permanent'] == true,
    );
  }

  final int id;
  final String titre;
  final int ordre;
  final List<LeconSummary> lecons;
  final DateTime? retraitPrevuLe;
  final bool retraitPermanent;
}

/// Commentaire public affiché sur la fiche d'un cours publié.
class CommentaireItem {
  const CommentaireItem({
    required this.id,
    required this.auteurNom,
    required this.cibleType,
    required this.texte,
    this.moduleId,
    this.leconId,
    this.cibleTitre,
    this.date,
    this.modifieLe,
    this.peutModifier = false,
  });

  factory CommentaireItem.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'];
    final rawMod = json['modifie_le'];
    return CommentaireItem(
      id: json['id'] is int ? json['id'] as int : 0,
      auteurNom:
          json['auteur_nom'] is String ? json['auteur_nom'] as String : '',
      cibleType:
          json['cible_type'] is String ? json['cible_type'] as String : 'cours',
      moduleId: json['module_id'] is int ? json['module_id'] as int : null,
      leconId: json['lecon_id'] is int ? json['lecon_id'] as int : null,
      cibleTitre:
          json['cible_titre'] is String ? json['cible_titre'] as String : null,
      texte: json['texte'] is String ? json['texte'] as String : '',
      date: rawDate is String ? DateTime.tryParse(rawDate) : null,
      modifieLe: rawMod is String ? DateTime.tryParse(rawMod) : null,
      peutModifier: json['peut_modifier'] == true,
    );
  }

  final int id;
  final String auteurNom;
  final String cibleType;
  final int? moduleId;
  final int? leconId;
  final String? cibleTitre;
  final String texte;
  final DateTime? date;
  final DateTime? modifieLe;
  final bool peutModifier;
}

/// Résumé d'un cours publié dans le catalogue.
class CoursSummary {
  const CoursSummary({
    required this.id,
    required this.titre,
    required this.description,
    required this.tags,
    required this.editeur,
    required this.instructeurs,
    required this.nbModulesActifs,
    required this.nbLeconsActives,
    required this.nbAvis,
    this.langue,
    this.niveau,
    this.dureeEstimeeMin,
    this.miniature,
    this.noteMoyenne,
    this.publieLe,
    this.retraitPrevuLe,
    this.retraitPermanent = false,
  });

  factory CoursSummary.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final rawEditeur = json['editeur'];
    final rawInstructeurs = json['instructeurs'];
    final rawNote = json['note_moyenne'];
    final rawPublie = json['publie_le'];
    final rawRetrait = json['retrait_prevu_le'];

    return CoursSummary(
      id: json['id'] is int ? json['id'] as int : 0,
      titre: json['titre'] is String ? json['titre'] as String : '',
      description:
          json['description'] is String ? json['description'] as String : '',
      langue: json['langue'] is String ? json['langue'] as String : null,
      niveau: json['niveau'] is String ? json['niveau'] as String : null,
      dureeEstimeeMin: json['duree_estimee_min'] is int
          ? json['duree_estimee_min'] as int
          : null,
      miniature:
          json['miniature'] is String ? json['miniature'] as String : null,
      tags: rawTags is List
          ? rawTags.whereType<String>().toList(growable: false)
          : const [],
      editeur: rawEditeur is Map<String, dynamic>
          ? EditeurInfo.fromJson(rawEditeur)
          : const EditeurInfo(id: 0, type: '', nom: ''),
      instructeurs: rawInstructeurs is List
          ? rawInstructeurs
              .whereType<Map<String, dynamic>>()
              .map(CoursInstructeurInfo.fromJson)
              .toList(growable: false)
          : const [],
      nbModulesActifs: json['nb_modules_actifs'] is int
          ? json['nb_modules_actifs'] as int
          : 0,
      nbLeconsActives: json['nb_lecons_actives'] is int
          ? json['nb_lecons_actives'] as int
          : 0,
      noteMoyenne: rawNote is num ? rawNote.toDouble() : null,
      nbAvis: json['nb_avis'] is int ? json['nb_avis'] as int : 0,
      publieLe: rawPublie is String ? DateTime.tryParse(rawPublie) : null,
      retraitPrevuLe:
          rawRetrait is String ? DateTime.tryParse(rawRetrait) : null,
      retraitPermanent: json['retrait_permanent'] == true,
    );
  }

  final int id;
  final String titre;
  final String description;
  final String? langue;
  final String? niveau;
  final int? dureeEstimeeMin;
  final String? miniature;
  final List<String> tags;
  final EditeurInfo editeur;
  final List<CoursInstructeurInfo> instructeurs;
  final int nbModulesActifs;
  final int nbLeconsActives;
  final double? noteMoyenne;
  final int nbAvis;
  final DateTime? publieLe;
  final DateTime? retraitPrevuLe;
  final bool retraitPermanent;

  String get dureeLabel {
    final lessonWord = nbLeconsActives > 1 ? 'leçons' : 'leçon';
    final minutes = dureeEstimeeMin;
    if (minutes == null || minutes <= 0) {
      return '$nbLeconsActives $lessonWord';
    }
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    final duration = hours > 0 ? '${hours}h ${rem}min' : '${rem}min';
    return '$nbLeconsActives $lessonWord · $duration';
  }

  String? get ratingLabel {
    final note = noteMoyenne;
    if (note == null) {
      return null;
    }
    return '${note.toStringAsFixed(1).replaceAll('.', ',')} ★';
  }
}

/// Fiche détaillée d'un cours publié.
class CoursDetail {
  const CoursDetail({
    required this.summary,
    required this.modules,
    required this.commentaires,
  });

  factory CoursDetail.fromJson(Map<String, dynamic> json) {
    final rawModules = json['modules'];
    final rawComments = json['commentaires'];
    return CoursDetail(
      summary: CoursSummary.fromJson(json),
      modules: rawModules is List
          ? rawModules
              .whereType<Map<String, dynamic>>()
              .map(ModuleSummary.fromJson)
              .toList(growable: false)
          : const [],
      commentaires: rawComments is List
          ? rawComments
              .whereType<Map<String, dynamic>>()
              .map(CommentaireItem.fromJson)
              .toList(growable: false)
          : const [],
    );
  }

  final CoursSummary summary;
  final List<ModuleSummary> modules;
  final List<CommentaireItem> commentaires;
}
