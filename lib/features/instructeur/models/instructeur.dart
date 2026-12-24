// Modèles typés de l'espace instructeur (API 08).

class InstructeurProfil {
  const InstructeurProfil({
    required this.id,
    required this.nom,
    required this.typeProfil,
    this.photo,
    this.bio,
    this.creeLe,
    this.retireLe,
  });

  factory InstructeurProfil.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final nom = json['nom'];
    final typeProfil = json['type_profil'];
    if (id is! int || nom is! String || typeProfil is! String) {
      throw const FormatException('Réponse profil instructeur invalide.');
    }
    return InstructeurProfil(
      id: id,
      nom: nom,
      typeProfil: typeProfil,
      photo: json['photo'] is String ? json['photo'] as String : null,
      bio: json['bio'] is String ? json['bio'] as String : null,
      creeLe: _parseDate(json['cree_le']),
      retireLe: _parseDate(json['retire_le']),
    );
  }

  final int id;
  final String nom;
  final String typeProfil;
  final String? photo;
  final String? bio;
  final DateTime? creeLe;
  final DateTime? retireLe;

  String get initiales {
    final parts = nom
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return String.fromCharCode(parts.first.runes.first).toUpperCase();
    }
    final first = String.fromCharCode(parts.first.runes.first);
    final last = String.fromCharCode(parts.last.runes.first);
    return '$first$last'.toUpperCase();
  }

  static DateTime? _parseDate(Object? value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}

class InstructeurCours {
  const InstructeurCours({
    required this.id,
    required this.editeurId,
    required this.titre,
    required this.description,
    required this.statut,
    required this.tags,
    this.langue,
    this.niveau,
    this.dureeEstimeeMin,
    this.miniature,
    this.publieLe,
    this.retireLe,
  });

  factory InstructeurCours.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final editeurId = json['editeur_id'];
    final titre = json['titre'];
    final description = json['description'];
    final statut = json['statut'];
    if (id is! int ||
        editeurId is! int ||
        titre is! String ||
        description is! String ||
        statut is! String) {
      throw const FormatException('Réponse cours instructeur invalide.');
    }
    final rawTags = json['tags'];
    return InstructeurCours(
      id: id,
      editeurId: editeurId,
      titre: titre,
      description: description,
      statut: statut,
      tags: rawTags is List
          ? rawTags.whereType<String>().toList(growable: false)
          : const [],
      langue: json['langue'] is String ? json['langue'] as String : null,
      niveau: json['niveau'] is String ? json['niveau'] as String : null,
      dureeEstimeeMin:
          json['duree_estimee_min'] is int ? json['duree_estimee_min'] as int : null,
      miniature:
          json['miniature'] is String ? json['miniature'] as String : null,
      publieLe: _parseDate(json['publie_le']),
      retireLe: _parseDate(json['retire_le']),
    );
  }

  final int id;
  final int editeurId;
  final String titre;
  final String description;
  final String statut;
  final List<String> tags;
  final String? langue;
  final String? niveau;
  final int? dureeEstimeeMin;
  final String? miniature;
  final DateTime? publieLe;
  final DateTime? retireLe;

  bool get estPublie => statut == 'publie';
  bool get estBrouillon => statut == 'brouillon';
  bool get estRetire => statut == 'retire';

  String get dureeLabel {
    final minutes = dureeEstimeeMin;
    if (minutes == null || minutes <= 0) {
      return 'Durée non définie';
    }
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (hours == 0) {
      return '$rest min';
    }
    if (rest == 0) {
      return '$hours h';
    }
    return '$hours h $rest min';
  }

  String get metaLabel {
    final parts = <String>[
      if (langue != null && langue!.trim().isNotEmpty) langue!.trim(),
      if (niveau != null && niveau!.trim().isNotEmpty) niveau!.trim(),
      dureeLabel,
    ];
    return parts.join(' · ');
  }

  static DateTime? _parseDate(Object? value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}

/// Corps de création ou de modification d'un cours.
class CoursSaisie {
  const CoursSaisie({
    required this.titre,
    required this.description,
    this.langue,
    this.niveau,
    this.dureeEstimeeMin,
    this.miniature,
    this.tags = const [],
  });

  final String titre;
  final String description;
  final String? langue;
  final String? niveau;
  final int? dureeEstimeeMin;
  final String? miniature;
  final List<String> tags;

  Map<String, dynamic> toJson() {
    return {
      'titre': titre.trim(),
      'description': description.trim(),
      'langue': _clean(langue),
      'niveau': _clean(niveau),
      'duree_estimee_min': dureeEstimeeMin,
      'miniature': _clean(miniature),
      'tags': tags,
    };
  }

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}

class StatistiquesCours {
  const StatistiquesCours({
    required this.coursId,
    required this.titre,
    required this.inscriptionsActives,
    required this.tauxCompletionPourcent,
    required this.tauxAbandonPourcent,
    required this.progressionMoyennePourcent,
    required this.noteMoyenne,
    required this.nbAvis,
    required this.nbCommentaires,
  });

  factory StatistiquesCours.fromJson(Map<String, dynamic> json) {
    final coursId = json['cours_id'];
    final titre = json['titre'];
    if (coursId is! int || titre is! String) {
      throw const FormatException('Réponse statistiques invalide.');
    }
    return StatistiquesCours(
      coursId: coursId,
      titre: titre,
      inscriptionsActives: _intValue(json['inscriptions_actives']),
      tauxCompletionPourcent: _doubleValue(json['taux_completion_pourcent']),
      tauxAbandonPourcent: _nullableDouble(json['taux_abandon_pourcent']),
      progressionMoyennePourcent:
          _doubleValue(json['progression_moyenne_pourcent']),
      noteMoyenne: _nullableDouble(json['note_moyenne']),
      nbAvis: _intValue(json['nb_avis']),
      nbCommentaires: _intValue(json['nb_commentaires']),
    );
  }

  final int coursId;
  final String titre;
  final int inscriptionsActives;
  final double tauxCompletionPourcent;
  final double? tauxAbandonPourcent;
  final double progressionMoyennePourcent;
  final double? noteMoyenne;
  final int nbAvis;
  final int nbCommentaires;

  static int _intValue(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return 0;
  }

  static double _doubleValue(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    return 0;
  }

  static double? _nullableDouble(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    return null;
  }
}

/// Totaux d'affichage calculés depuis les statistiques par cours publié.
class StatistiquesGlobales {
  const StatistiquesGlobales({
    required this.inscriptionsActives,
    required this.tauxCompletionPourcent,
    required this.progressionMoyennePourcent,
    required this.noteMoyenne,
    required this.nbAvis,
    required this.nbCommentaires,
  });

  factory StatistiquesGlobales.fromList(List<StatistiquesCours> lignes) {
    var inscriptions = 0;
    var completionWeighted = 0.0;
    var progressionWeighted = 0.0;
    var noteWeighted = 0.0;
    var avis = 0;
    var commentaires = 0;

    for (final ligne in lignes) {
      inscriptions += ligne.inscriptionsActives;
      completionWeighted +=
          ligne.tauxCompletionPourcent * ligne.inscriptionsActives;
      progressionWeighted +=
          ligne.progressionMoyennePourcent * ligne.inscriptionsActives;
      final note = ligne.noteMoyenne;
      if (note != null && ligne.nbAvis > 0) {
        noteWeighted += note * ligne.nbAvis;
      }
      avis += ligne.nbAvis;
      commentaires += ligne.nbCommentaires;
    }

    return StatistiquesGlobales(
      inscriptionsActives: inscriptions,
      tauxCompletionPourcent:
          inscriptions == 0 ? 0 : completionWeighted / inscriptions,
      progressionMoyennePourcent:
          inscriptions == 0 ? 0 : progressionWeighted / inscriptions,
      noteMoyenne: avis == 0 ? null : noteWeighted / avis,
      nbAvis: avis,
      nbCommentaires: commentaires,
    );
  }

  final int inscriptionsActives;
  final double tauxCompletionPourcent;
  final double progressionMoyennePourcent;
  final double? noteMoyenne;
  final int nbAvis;
  final int nbCommentaires;
}
