# FormaFlow — Application mobile d'e-learning

Application mobile d'e-learning en français. Elle permet de découvrir un catalogue de cours, de s'y inscrire, de suivre sa progression leçon par leçon et de reprendre là où l'apprenant s'est arrêté. Elle prévoit aussi un espace pour les instructeurs indépendants et les organisations.

## Membres du groupe

- Sossou A. Credel
- AZIFAN Miguel
- OGOUDJOBI Maxime
- SANOUSSI Kamal Deen

## État du projet

| Groupe | Fonctionnalités | État |
|---|---|---|
| A — Architecture et fondations | 01 Architecture et modèle de données, 02 Socle Flutter et design system | Terminé et mergé |
| B — Parcours apprenant | 03 Authentification, 04 Catalogue, 05 Inscription et Mon apprentissage, 06 Lecture et progression, 07 Commentaires et évaluations | Terminé et mergé |
| C — Gestion des contenus | 08 Espace instructeur, 09 Espace organisation | À faire |
| D — Services transversaux | 10 Notifications in-app, 11 Cycle de vie et statistiques | À faire |

Dernières vérifications : `flutter analyze` sans erreur, `flutter test` : 35 tests réussis.

## Stack technique

- **Application** : Flutter (Dart 3.14.4), Material 3, Riverpod, go_router.
- **Réseau et stockage** : `http`, `flutter_secure_storage` pour le jeton Sanctum.
- **Interface** : design system FormaFlow (thème clair et sombre), `google_fonts`, `material_symbols_icons`.
- **API** : Laravel 13 + Sanctum, dans un dépôt séparé `elearning_api`.
- **Base de données** : MySQL 8.0+ (MariaDB 10.11.16 en local), modèle v2.3 à 12 tables.

## Lancer l'application

```bash
flutter pub get
flutter run
```

L'API est attendue sur `http://127.0.0.1:8000/api/v1` par défaut.
Pour une autre adresse (par exemple l'émulateur Android) :

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

## Structure du dépôt

- `lib/core/` — configuration, client HTTP, stockage du jeton, thème, routeur.
- `lib/features/` — écrans, providers et repositories par fonctionnalité (`auth`, `catalogue`, `mon_apprentissage`, `instructeur`, `organisation`).
- `lib/shared/` — composants réutilisables.
- `test/` — tests unitaires et tests de providers.
- `elearning app context/` — documents de référence : contexte, modèle de données, fiches des fonctionnalités, suivi d'avancement.
- `LIVRABLE.md` et `LIVRABLE.pdf` — cahier des charges du projet.

## Documentation

- `elearning app context/progress-tracker.md` — avancement et décisions.
- `elearning app context/features/` — spécifications des 11 fonctionnalités.
- `elearning app context/project-overview.md` — périmètre et objectifs.
- `LIVRABLE.md` / `LIVRABLE.pdf` — cahier des charges complet.
