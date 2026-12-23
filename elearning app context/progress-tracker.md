# Progress Tracker

## Current Phase

- Groupe A — 01 terminée, 02 à démarrer

## Current Goal

- 02 Socle Flutter et design system.

## Completed

- **01 Architecture et modèle de données** — groupe A — branche `feature/01-architecture-et-modele-de-donnees` — 23/12/2026.
  - Arborescence `lib/core`, `lib/features/*`, `lib/shared`, `test/core/network`.
  - `lib/core/config/app_config.dart` : `AppConfig.apiBaseUrl` (`http://127.0.0.1:8000/api/v1` par défaut, surcharge `--dart-define=API_BASE_URL`).
  - `lib/core/network/api_envelope.dart` : `ApiError`, `extractData`.
  - Vérifications : `flutter analyze` sans avertissement, `flutter test` 6 tests réussis.

## In Progress

- None yet.

## Next Up

- 02 Socle Flutter et design system (thème FormaFlow, navigation `go_router`, client HTTP, stockage du jeton, remplacement de `material_ui`).

## Open Questions

- Aucune pour la fonctionnalité 01.

## Architecture Decisions

- L'API Laravel vit dans un second dépôt `elearning_api`. Ce dépôt reste une application Flutter pure (Q1).
- Adresse de base de l'API par défaut : `http://127.0.0.1:8000/api/v1`, surcharge avec `--dart-define=API_BASE_URL` (émulateur Android : `10.0.2.2`) (Q2).
- En 02, remplacer le paquet `material_ui` par `package:flutter/material.dart` (Q3).
- `ApiError` et `extractData` restent dans 01 comme contrat partagé, dans `lib/core/network/api_envelope.dart` (Q4).

## Session Notes

- Groupe A attribué au collaborateur.
- Une branche par fonctionnalité : `feature/<numéro>-<nom>`. 01 utilise `feature/01-architecture-et-modele-de-donnees`.
- Les modifications de 01 sont sur la branche, pas encore commitées.
