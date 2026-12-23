/// Rôle déduit de l'utilisateur (non stocké en base).
enum UtilisateurRole {
  apprenant('apprenant', 'Apprenant'),
  instructeurIndependant(
    'instructeur_independant',
    'Instructeur indépendant',
  ),
  adminOrganisation('admin_organisation', 'Admin d’organisation');

  const UtilisateurRole(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static UtilisateurRole fromApi(Object? value) {
    if (value is String) {
      for (final role in UtilisateurRole.values) {
        if (role.apiValue == value) {
          return role;
        }
      }
    }
    return UtilisateurRole.apprenant;
  }
}

/// Représentation typée d'un `Utilisateur` renvoyé par `/api/v1/auth/*`.
class Utilisateur {
  const Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    this.objectifQuotidienLecons,
    this.fuseauHoraire,
    this.creeLe,
  });

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final nom = json['nom'];
    final email = json['email'];
    if (id is! int || nom is! String || email is! String) {
      throw const FormatException('Réponse utilisateur invalide.');
    }

    final rawGoal = json['objectif_quotidien_lecons'];
    final rawTz = json['fuseau_horaire'];
    final rawCreatedAt = json['cree_le'];

    return Utilisateur(
      id: id,
      nom: nom,
      email: email,
      role: UtilisateurRole.fromApi(json['role']),
      objectifQuotidienLecons: rawGoal is int ? rawGoal : null,
      fuseauHoraire: rawTz is String ? rawTz : null,
      creeLe: rawCreatedAt is String ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }

  final int id;
  final String nom;
  final String email;
  final UtilisateurRole role;
  final int? objectifQuotidienLecons;
  final String? fuseauHoraire;
  final DateTime? creeLe;

  /// Initiales simples (max 2 caractères) pour l'avatar sans photo.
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
}

/// Réponse de `/auth/register` et `/auth/login`.
class AuthSession {
  const AuthSession({required this.token, required this.utilisateur});

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final token = json['token'];
    final rawUser = json['utilisateur'];
    if (token is! String ||
        token.isEmpty ||
        rawUser is! Map<String, dynamic>) {
      throw const FormatException('Réponse de session invalide.');
    }
    return AuthSession(
      token: token,
      utilisateur: Utilisateur.fromJson(rawUser),
    );
  }

  final String token;
  final Utilisateur utilisateur;
}
