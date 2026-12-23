# 03 — Authentification et compte

- **Groupe** : B — Parcours apprenant
- **Statut** : Terminée (23 décembre 2026) — vérifiée par tests Laravel et Flutter
- **Dépend de** : 01 (contrat JSON, config), 02 (socle Flutter, thème, `ApiClient`, `TokenStorage`, routeur) et dépôt `elearning_api` (à créer dans `C:\Users\HP-PC\elearning_api`)
- **Prérequis pour** : 04 à 11 (tout ce qui exige un jeton Sanctum)
- **Branche** : `feature/03-authentification-et-compte`

## Objectif

Permettre à un utilisateur de créer un compte, se connecter, consulter et mettre à jour son compte courant (dont l'objectif journalier), et se déconnecter, via Laravel Sanctum (jetons d'API) et l'application Flutter.

## Comportement attendu

- **Inscription** : email + mot de passe + nom ; création de l'`Utilisateur`, retour d'un jeton Sanctum et du profil.
- **Connexion** : email + mot de passe ; retour d'un jeton Sanctum et du profil.
- **Session** : le jeton est stocké uniquement via `TokenStorage` (`flutter_secure_storage`, clé `auth_token`) et joint en `Authorization: Bearer <token>` par `ApiClient`.
- **Restauration au lancement** : si un jeton est stocké, appel `GET /auth/me` pour charger l'utilisateur courant.
- **Déconnexion** : révocation du jeton côté Laravel puis `TokenStorage.clear()` côté Flutter.
- **Compte courant / profil** : affichage du nom, de l'email, du rôle déduit (apprenant / instructeur indépendant / admin d'organisation) et édition de `objectif_quotidien_lecons`.
- **Catalogue public** : la consultation du catalogue reste accessible sans jeton (règle d'`architecture-context.md`).

## Périmètre inclus

- Côté `elearning_api` (Laravel) : migration `utilisateurs` (plus lecture du rôle — voir Q4), modèle `Utilisateur` (`$timestamps = false`, `mot_de_passe` `$hidden` et haché), Form Requests, `AuthService`, `AuthController`, `UtilisateurResource`, routes `/api/v1/auth/*`, tests `php artisan test`.
- Côté `elearning_app` (Flutter, dans `lib/features/auth/`) : modèles typés (`fromJson`), repository (via `ApiClient` et `TokenStorage`), providers Riverpod, écran `Connexion et inscription` (maquette `connexion_et_inscription/`), écran `Profil et compte` (maquette `profil_et_compte/`), tests unitaires (JSON + providers).

## Périmètre exclu

- Inscription à un cours, désinscription, « Mon apprentissage » (05).
- Flux « Devenir instructeur indépendant » (08) et « Créer une organisation » (09) — les entrées de la maquette profil restent hors logique métier 03.
- Boutons recherche (04) et notifications (10) de l'en-tête du profil.
- Suppression de compte et transfert d'admin (*Out of Scope*, `project-overview.md`).
- Onboarding dédié (*Out of Scope*).
- Mot de passe oublié / réinitialisation (absent des specs ; voir Q5).
- Changement de fuseau horaire (point différé dans `project-overview.md`).

## Contrat API proposé (à valider)

Préfixe commun : `/api/v1`. En-têtes : `Accept: application/json`, `Content-Type: application/json` (sur les requêtes avec corps), `Authorization: Bearer <token>` pour les routes protégées.

> Les chemins exacts ci-dessous ne figurent pas dans les documents existants : ils respectent les conventions de `code-standards.md` et doivent être validés avant implémentation.

### Endpoints

| Méthode | Chemin | Auth | Corps JSON | Succès | Données `data` |
|---|---|---|---|---|---|
| `POST` | `/auth/register` | Non | `{ "nom", "email", "mot_de_passe" }` | `201` | `{ "token": "...", "utilisateur": Utilisateur }` |
| `POST` | `/auth/login` | Non | `{ "email", "mot_de_passe" }` | `200` | `{ "token": "...", "utilisateur": Utilisateur }` |
| `POST` | `/auth/logout` | Oui | — | `200` | `null` |
| `GET` | `/auth/me` | Oui | — | `200` | `Utilisateur` |
| `PATCH` | `/auth/me` | Oui | `{ "objectif_quotidien_lecons"?: int\|null, "nom"?: string }` (voir Q6) | `200` | `Utilisateur` |

### Objet `Utilisateur` renvoyé (`UtilisateurResource`)

Basé strictement sur `data-model.md` + déduction du rôle (`architecture-context.md`) :

```json
{
  "id": 1,
  "nom": "Léa Moreau",
  "email": "lea.moreau@universite.fr",
  "objectif_quotidien_lecons": 5,
  "fuseau_horaire": null,
  "cree_le": "2026-12-23T15:00:00Z",
  "role": "apprenant"
}
```

- `mot_de_passe` n'est **jamais** renvoyé.
- `role` est calculé (non stocké en base) : `"admin_organisation"` | `"instructeur_independant"` | `"apprenant"` (noms exacts à confirmer, voir Q4).

### Contrat d'erreurs

Forme imposée par `code-standards.md` et lue par `ApiError` / `ApiException` :

```json
{
  "message": "...",
  "errors": { "champ": ["..."] }
}
```

| Code | Cas | Détail `errors` |
|---|---|---|
| `401` | Non connecté, jeton absent/invalide/révoqué, ou identifiants invalides sur `/auth/login` | `{}` ou non renseigné |
| `403` | Action interdite | `{}` |
| `404` | Ressource introuvable | `{}` |
| `422` | Données invalides (champ manquant, email mal formé, email déjà utilisé selon Q2, `objectif_quotidien_lecons` invalide) | `{ "email": ["..."], "mot_de_passe": ["..."], ... }` |
| Réseau | Serveur absent, coupure, délai > 15 s (géré côté Flutter par `NetworkException`) | — |

## Règles métier (issues des documents uniquement)

1. L'authentification utilise email + mot de passe et Laravel Sanctum (jeton par appareil, révoqué à la déconnexion).
2. Aucune colonne `role` en base : rôle déduit des tables `Organisation` (`admin_utilisateur_id`) et `ProfilInstructeur` (`type_profil = 'independant'`), sinon apprenant.
3. Les deux premiers rôles sont mutuellement exclusifs.
4. `mot_de_passe` est haché et `$hidden`.
5. Dates enregistrées en UTC ; `$timestamps = false` sur les modèles Eloquent (`cree_le`).
6. Toute validation et autorisation est faite par Laravel ; Flutter n'applique aucune règle de sécurité.
7. Le jeton n'est lu/écrit que via `lib/core/` (`TokenStorage`).

## États d'interface (chargement, erreur, vide)

- **Connexion / Inscription** : chargement (bouton désactivé + indicateur pendant l'appel), erreur (message global `ApiException.message` / `NetworkException.message` + erreurs par champ `errors`), vide (champs vierges initiaux).
- **Profil et compte** :
  - chargement (lecture `/auth/me` ou mise à jour de l'objectif) ;
  - erreur (message + bouton « Réessayer » ; si 401 selon Q1) ;
  - non connecté / vide (invitation à se connecter ouvrant l'écran Connexion/Inscription).

## Fichiers et dossiers concernés

- **Dans `elearning_app` (périmètre 03)** :
  - `lib/features/auth/` (nouveaux fichiers : modèles, repository, providers, écrans)
  - `test/features/auth/` (tests unitaires `fromJson` et providers)
  - `elearning app context/features/03-authentification-et-compte.md` (cette fiche)
- **Fichiers partagés (accord requis avant modification)** :
  - `lib/core/router/app_routes.dart` (route de connexion, ex. `/connexion`)
  - `lib/core/router/app_router.dart` (brancher `ProfilPage` sur `/profil` et la route de connexion)
  - `elearning app context/progress-tracker.md` (mise à jour après validation)
- **Fichiers protégés (ne pas modifier)** : `project-overview.md`, `stitch_plateforme_e_learning_mobile/`, `modele-donnees-elearning.canvas`, `lib/core/theme/*`, `lib/shared/widgets/*`, `pubspec.yaml` / `pubspec.lock`, `features/01..02` et `04..11`.
- **Second dépôt `elearning_api`** (ne pas créer avant confirmation) : migrations, `app/Models/Utilisateur.php`, `app/Http/Requests/`, `app/Services/AuthService.php`, `app/Http/Controllers/Api/AuthController.php`, `app/Http/Resources/UtilisateurResource.php`, `routes/api.php`, `tests/Feature/AuthTest.php`.

## Critères de validation & tests attendus

- Laravel (`php artisan test`) :
  - inscription valide → `201`, jeton retourné, `mot_de_passe` haché et absent du JSON ;
  - connexion valide → `200`, jeton retourné ; identifiants invalides → `401` ;
  - `/auth/me` sans jeton → `401` ; avec jeton → `200` et rôle déduit correct ;
  - `/auth/logout` révoque le jeton (un `/auth/me` ultérieur renvoie `401`) ;
  - `PATCH /auth/me` met à jour `objectif_quotidien_lecons` (et rejette les entrées invalides en `422`).
- Flutter (`flutter analyze` sans avertissement + `flutter test`) :
  - parsing JSON `Utilisateur` et réponse auth (y compris champs optionnels `null`) ;
  - providers auth : connexion, inscription, restauration de session, déconnexion, gestion `ApiException` (401/422) et `NetworkException`.

## Décisions validées (23 décembre 2026)

- **Q1 — 401 / session expirée** : sur `401` (route authentifiée), effacer le jeton via `TokenStorage.clear()` et repasser l'utilisateur en déconnecté (aligné avec Q5 de 02).
- **Q2 — Email déjà utilisé** : retourner une réponse `422` Laravel standard sur le champ `email` (`UNIQUE` dans `data-model.md`).
- **Q3 — Validation** : `mot_de_passe` minimum 8 caractères (sans champ confirmation, fidèle à la maquette) ; `objectif_quotidien_lecons` entier `>= 1` ou `null` (pas de borne max inventée ; raccourcis UI `3 / 5 / 8`).
- **Q4 — Tables & `role`** : migrations des tables nécessaires au rôle (`utilisateurs`, `editeurs`, `organisations`, `profils_instructeurs`) ou socle des 12 tables v2.3 conformes à `data-model.md`. Libellés JSON : `"apprenant"`, `"instructeur_independant"`, `"admin_organisation"`.
- **Q5 — Écarts maquette / specs** : lien « Mot de passe oublié ? » masqué (absent des specs) ; avatar affiché avec initiales/icône (pas de colonne `photo` dans `Utilisateur`).
- **Q6 — `PATCH /auth/me`** : `objectif_quotidien_lecons` et `nom` modifiables (tous deux `sometimes`).
- **Q7 — `elearning_api` & chemins** : création du dépôt `C:\Users\HP-PC\elearning_api` et validation des chemins `/api/v1/auth/register`, `/auth/login`, `/auth/logout`, `/auth/me`.
- **Fichiers partagés autorisés** : `progress-tracker.md`, `lib/core/router/app_routes.dart`, `lib/core/router/app_router.dart`.
