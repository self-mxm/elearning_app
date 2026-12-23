# Progress Tracker

## Current Phase

- Groupe A — 01 et 02 terminées, prêt pour 03

## Current Goal

- 03 Authentification et compte (groupe B), après création du second dépôt `elearning_api`.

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

## In Progress

- None yet.

## Next Up

- 03 Authentification et compte (groupe B), après création du second dépôt `elearning_api`.

## Open Questions

- Aucune pour la fonctionnalité 01.
- Aucune pour la fonctionnalité 02.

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
