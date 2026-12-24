# Progress Tracker

## Current Phase

- Groupe C — 08 Espace instructeur implémentée et vérifiée (périmètre réduit) sur la branche `feature/08-espace-instructeur`.

## Current Goal

- Faire relire l'espace instructeur et préparer le commit local sur accord, sans push.

## Completed

- **01 Architecture et modèle de données** — groupe A — branche `feature/01-architecture-et-modele-de-donnees` — 23/12/2026.
  - Arborescence `lib/core`, `lib/features/*`, `lib/shared`, `test/core/network`.
  - `lib/core/config/app_config.dart` : `AppConfig.apiBaseUrl` (`http://127.0.0.1:8000/api/v1` par défaut, surcharge `--dart-define=API_BASE_URL`).
  - `lib/core/network/api_envelope.dart` : `ApiError`, `extractData`.
  - Vérifications : `flutter analyze` sans avertissement, `flutter test` 6 tests réussis.

- **02 Socle Flutter et design system** — groupe A — branche `feature/02-socle-flutter-et-design-system` — 23/12/2026.
  - Thème FormaFlow : `lib/core/theme/` (`AppColors`, `AppSpacing`, `AppRadius`, `AppMotion`, `AppTheme.dark`, `AppTheme.light`), polices via `google_fonts`.
  - Navigation : `lib/core/router/` (`AppRoutes`, `appRouter`, `AppShell`, `PlaceholderPage`), barre flottante à 4 onglets (`/catalogue`, `/mon-apprentissage`, `/studio`, `/profil`).
  - Composants partagés : `lib/shared/widgets/` (`PrimaryButton`, `SecondaryButton`, `RoundIconButton`, `AppFilterChip`, `StatusBadge`, `AppProgressBar`, `WarningCard`, `CourseCard`, `FloatingNavBar`).
  - Réseau : `ApiClient`, `ApiException`, `NetworkException` ; délai 15 s via `AppConfig.requestTimeout`.
  - Jeton : `TokenStorage` (`flutter_secure_storage`, clé `auth_token`).
  - Coquille : `lib/main.dart` (`ProviderScope`, `MaterialApp.router`, thème selon le réglage du téléphone).
  - Dépendances : `material_ui` conservé ; ajout de `flutter_riverpod`, `go_router`, `http`, `flutter_secure_storage`, `google_fonts`, `material_symbols_icons`.
  - Vérifications : `flutter analyze` sans avertissement, `flutter test` 21 tests réussis (6 de 01 + 15 de 02).
  - PR #1 mergée dans `master` le 23/12/2026 : commit `00da6c3` (`Merge pull request #1 from self-mxm/feature/02-socle-flutter-et-design-system`). Écran vérifié par le propriétaire.

- **03 Authentification et compte** — groupe B — branche `feature/03-authentification-et-compte` — 23/12/2026.
  - Dépôt API créé : `C:\Users\HP-PC\elearning_api` (Laravel 13 + Sanctum, migration des 12 tables v2.3 fidèle à `data-model.md`, compatible MySQL 8.0.16+ et SQLite tests).
  - Routes API `/api/v1/auth/` : `POST register`, `POST login`, `POST logout`, `GET me`, `PATCH me` (`AuthController`, `AuthService`, `UtilisateurResource`, Form Requests).
  - Flutter `lib/features/auth/` : `Utilisateur`, `AuthSession`, `AuthRepository`, `AuthController` / providers Riverpod, `AuthPage` (sans lien « Mot de passe oublié ? »), `ProfilPage` (avatar initiales, raccourcis objectif `3 / 5 / 8`, déconnexion).
  - Fichiers partagés modifiés (validés) : `lib/core/router/app_routes.dart` (`/connexion`), `lib/core/router/app_router.dart` (`ProfilPage` sur `/profil`, `AuthPage` sur `/connexion`).
  - Vérifications : `php artisan test --filter=AuthTest` (`7/7`, `41` assertions), `flutter analyze` sans avertissement, `flutter test` (`31/31` réussis).

- **04 Catalogue et fiche cours** — groupe B — branche `feature/03-authentification-et-compte` — 23/12/2026.
  - Fiche : `elearning app context/features/04-catalogue-et-fiche-cours.md`.
  - API `elearning_api` : `GET /api/v1/cours` (publiés uniquement, filtres `q`, `langue`, `niveau`, `tag`, `duree_max`), `GET /api/v1/cours/{cours}` (`404` si brouillon/retiré, modules/leçons actifs, tous instructeurs retirés inclus, note moyenne dérivée, commentaires publics).
  - Flutter `lib/features/catalogue/` : modèles typés, `CatalogueFilters`, `CatalogueRepository`, providers Riverpod, `CataloguePage`, `CourseDetailPage`, tests (`test/features/catalogue/catalogue_test.dart`).
  - Reste : accord pour brancher `CataloguePage` et `CourseDetailPage` dans `app_routes.dart` / `app_router.dart`.

- **05 Inscription et Mon apprentissage** — groupe B — branche `feature/03-authentification-et-compte` — 23/12/2026.
  - Fiche : `elearning app context/features/05-inscription-et-mon-apprentissage.md`.
  - API `elearning_api` : `GET /api/v1/inscriptions` (`?statut=`, exclut cours retirés, objectif journalier UTC), `POST /api/v1/cours/{cours}/inscriptions`, `DELETE /api/v1/inscriptions/{inscription}` (soft delete + suppression `progression_lecons` en transaction).
  - Flutter `lib/features/mon_apprentissage/` : modèles typés, `ApprentissageRepository`, providers Riverpod, `MonApprentissagePage`, tests (`test/features/mon_apprentissage/apprentissage_test.dart`).
  - Reste : accord pour brancher `MonApprentissagePage` dans `app_router.dart`.

- **06 Lecture et progression** — groupe B — branche `feature/03-authentification-et-compte` — 23/12/2026.
  - Fiche : `elearning app context/features/06-lecture-et-progression.md`.
  - API `elearning_api` : `GET /api/v1/inscriptions/{inscription}/progression`, `GET .../lecons/{lecon}`, `POST .../lecons/{lecon}/completer` (idempotent, reprise `(Module.ordre, Lecon.ordre)`, complétion dérivée non stockée, Policy `403` si autre utilisateur).
  - Flutter `lib/features/mon_apprentissage/screens/lesson_reader_page.dart` + tests JSON.
  - Reste : accord pour brancher `LessonReaderPage` dans `app_routes.dart` / `app_router.dart`.

- **07 Commentaires et évaluations** — groupe B — branche `feature/03-authentification-et-compte` — 23/12/2026.
  - Fiche : `elearning app context/features/07-commentaires-et-evaluations.md`.
  - API `elearning_api` : `POST /api/v1/inscriptions/{inscription}/commentaires` (cours, module ou leçon, jamais les deux), `PATCH /api/v1/commentaires/{commentaire}`, `PUT /api/v1/inscriptions/{inscription}/note` (1..5 uniquement après complétion du cours, modifiable tant que l'inscription est active).
  - Flutter : méthodes `addComment`, `updateComment`, `setNote` dans `ApprentissageRepository` + affichage des commentaires publics dans `CourseDetailPage`.
  - Flutter `lib/features/mon_apprentissage/widgets/feedback_dialogs.dart` : dialogues `showCommentDialog`, `showEditCommentDialog`, `showRatingDialog` (1–5 ★ après complétion) et `showUnenrollConfirmDialog` (confirmation de perte de progression), branchés dans `LessonReaderPage`, `MonApprentissagePage` (dont « Se désinscrire » et « Revoir » sur cours terminé) et `CourseDetailPage` (« Modifier » sur `peut_modifier`, redirection `/connexion` sur `401` à l'inscription).
  - Filtre par tag ajouté dans `CataloguePage` (`setTag`).
  - API `CommentaireResource` : champ `peut_modifier` calculé côté serveur (selon `sanctum` + inscription active).
  - Routeur mis à jour (validé) : `lib/core/router/app_routes.dart` et `app_router.dart` (`CataloguePage`, `CourseDetailPage`, `MonApprentissagePage`, `LessonReaderPage`, `ProfilPage`, `AuthPage` ; `Studio` du groupe C inchangé).
  - Vérifications globales groupe B : `php artisan test` (`13/13`, `94` assertions), `flutter analyze` (`No issues found!`), `flutter test` (`35/35`).

- **08 Espace instructeur** — groupe C — branche `feature/08-espace-instructeur` — 24/12/2026.
  - Fiche : `elearning app context/features/08-espace-instructeur.md` validée en périmètre réduit.
  - Flutter `lib/features/instructeur/` : modèles `InstructeurProfil`, `InstructeurCours`, `CoursSaisie`, `StatistiquesCours`, `StatistiquesGlobales` ; `InstructeurRepository` ; providers Riverpod et `InstructeurActions` ; `StudioPage`, `CourseFormPage`, dialogue de modification du profil.
  - Écran Studio : gestion des états `401`, `403`, `404` (activation « Devenir instructeur »), erreur réseau avec « Réessayer » ; tableau de bord avec statistiques globales pondérées, liste des cours, profil ; création/modification, publication et demande de retrait d'un cours.
  - Routeur : onglet Studio branché sur `StudioPage` ; routes `/studio/cours/nouveau` et `/studio/cours/:coursId/modifier` ; entrée « Devenir instructeur indépendant » du profil ouvre Studio.
  - API utilisée : `GET/POST/PATCH /instructeur/profil`, `GET/POST /instructeur/cours`, `GET/PATCH /instructeur/cours/{cours}`, `POST /instructeur/cours/{cours}/publier`, `POST /instructeur/cours/{cours}/retirer`, `GET /instructeur/statistiques`.
  - Limites : modules et leçons et feedbacks récents hors périmètre (pas de routes API de lecture) ; la demande de retrait est affichée localement après l'action, car la Resource cours ne renvoie pas `retrait_annonce_le` ; le retrait programmé/permanent relève d'API 11.
  - Tests : `test/features/instructeur/instructeur_test.dart` (12 tests : modèles, repository, providers et actions).
  - Vérifications : `flutter analyze` (`No issues found!`), `flutter test` (`47/47` réussis, dont 12 de 08).

## In Progress

- None.

## Next Up

- **09 Espace organisation** — groupe C.
- Groupe D (`10` Notifications in-app, `11` Cycle de vie et statistiques).

## Open Questions

- Aucune pour la fonctionnalité 01.
- Aucune pour la fonctionnalité 02.
- API 08 : ajouter des routes `GET` pour lire les modules et leçons d'un cours, une route de liste des feedbacks et exposer `retrait_annonce_le` si l'état « Retrait demandé » doit persister après rechargement.
- API 08 : aucun fichier `InstructeurTest.php` dans `elearning_api/tests/Feature` ; prévoir un contrôle API séparé.

## Architecture Decisions

- L'API Laravel vit dans un second dépôt `elearning_api`. Ce dépôt reste une application Flutter pure (Q1 de 01).
- Adresse de base de l'API par défaut : `http://127.0.0.1:8000/api/v1`, surcharge avec `--dart-define=API_BASE_URL` (émulateur Android : `10.0.2.2`) (Q2 de 01).
- Q3 de 01 révisée en 02 : `material_ui` est conservé. Avec Flutter 3.50, `package:flutter/material.dart` est déprécié au profit de `package:material_ui/material_ui.dart`.
- `ApiError` et `extractData` restent dans 01 comme contrat partagé, dans `lib/core/network/api_envelope.dart` (Q4 de 01).
- 02 : dépendances `flutter_riverpod`, `go_router`, `http`, `flutter_secure_storage`, `google_fonts`, `material_symbols_icons`, plus `material_ui` conservé ; pas de génération de code (Q1 de 02).
- 02 : `CourseCard` créée dès 02 avec des paramètres d'affichage simples (Q2 de 02).
- 02 : les 4 onglets ouvrent une page temporaire « Écran à venir » (Q3 de 02).
- 02 : délai HTTP de 15 s dans `AppConfig.requestTimeout` (Q4 de 02).
- 02 : sur 401, `ApiClient` lève `ApiException` ; la déconnexion se fait en 03 (Q5 de 02).

## Session Notes

- Groupe A attribué au collaborateur.
- Une branche par fonctionnalité : `feature/<numéro>-<nom>`.
- 01 : commit `e7bf96f` sur `feature/01-architecture-et-modele-de-donnees`.
- 02 : spécification validée avant l'implémentation ; commit `d1e6250` sur `feature/02-socle-flutter-et-design-system`.
- 02 : pull request #1 créée puis mergée dans `master` le 23/12/2026 (`00da6c3`). `master` local synchronisé ; les branches 01 et 02 sont sur `origin`.
- 02 : `flutter analyze` a montré que `package:flutter/material.dart` est déprécié en Flutter 3.50 ; `material_ui` a donc été conservé et la décision Q3 de 01 corrigée.
- 08 : fiche rédigée puis validée le 24/12/2026 en périmètre réduit ; branche `feature/08-espace-instructeur` créée depuis `master`.
