# 01 — Architecture et modèle de données

- **Groupe** : A — Architecture et fondations
- **Statut** : Validée par le propriétaire du dépôt (23 décembre 2026)
- **Dépend de** : aucun
- **Prérequis pour** : 02 à 11
- **Branche** : `feature/01-architecture-et-modele-de-donnees`

## Documents de contexte lus

`project-overview.md`, `architecture-context.md`, `code-standards.md`, `data-model.md`, `ui-context.md`, `ai-workflow-rules.md`, `progress-tracker.md`, `stitch_plateforme_e_learning_mobile/formaflow_design_system.md`, `modele-donnees-elearning.canvas`, `pubspec.yaml`, `lib/main.dart`, `.gitignore`, `analysis_options.yaml`.

## État de départ constaté

- Flutter 3.50.4, Dart 3.14.4. Le projet compile avec `flutter_lints` activé.
- Le code est seulement `lib/main.dart` (écran « Hello World ! » avec le paquet `material_ui`).
- Aucun dossier `lib/core/`, `lib/features/`, `lib/shared/`, aucun test.
- Aucun code Laravel dans ce dépôt. Le dépôt ne contient que l'application Flutter.
- Les 12 tables du modèle v2.3 sont décrites dans `data-model.md` et dans le canvas. Le canvas correspond à `data-model.md`. En cas d'écart, `data-model.md` fait foi (adaptations MySQL).

## Objectif

Poser le cadre technique commun aux 10 fonctionnalités suivantes, côté Flutter :

1. l'arborescence de dossiers imposée par `architecture-context.md` et `code-standards.md` ;
2. la configuration unique de l'adresse de l'API (préfixe `/api/v1`) ;
3. le contrat d'échange JSON typé (succès `{ "data": ... }`, erreur `{ "message": "...", "errors": { "champ": ["..."] } }`) ;
4. le rappel des règles d'architecture et du modèle de données que les autres fonctionnalités doivent respecter.

Cette fonctionnalité n'ajoute aucun écran visible pour l'utilisateur.

## Comportement attendu

### 1. Arborescence Flutter

Créer les dossiers suivants, avec un fichier `.gitkeep` dans chaque dossier vide (Git ne suit pas les dossiers vides) :

```text
lib/
  core/
    config/
    network/
  features/
    auth/
    catalogue/
    mon_apprentissage/
    instructeur/
    organisation/
  shared/
test/
  core/
    network/
```

Les groupes B, C et D ajoutent ensuite leurs fichiers dans ces dossiers. Ils ne créent pas d'autre dossier racine dans `lib/`.

### 2. Configuration de l'API — `lib/core/config/app_config.dart`

Une seule classe, sans dépendance, qui expose l'adresse de base de l'API :

```text
AppConfig.apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://127.0.0.1:8000/api/v1')
```

- Valeur par défaut : `http://127.0.0.1:8000/api/v1` (serveur local `php artisan serve` + préfixe `/api/v1` de `code-standards.md`).
- Surcharge au lancement : `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1` pour un émulateur Android.
- Aucune autre classe ni aucun écran n'écrit une URL de l'API en dur : tous lisent `AppConfig.apiBaseUrl`.
- Aucun secret n'est stocké dans le code. Il n'existe pas de fichier `.env` dans l'application Flutter.

### 3. Contrat JSON — `lib/core/network/api_envelope.dart`

Deux éléments typés, sans dépendance externe, qui traduisent la forme des réponses décrite dans `code-standards.md` :

- `ApiError` : `message` (texte) et `errors` (`Map<String, List<String>>`, vide si absent). Constructeur `ApiError.fromJson(Map<String, dynamic>)`.
  - `{}` ou `message` absent → message générique : « Une erreur est survenue. ».
  - `errors` absent ou avec une valeur qui n'est pas une liste → `errors` vide ou champ ignoré, sans exception.
- `extractData(Object? body)` : renvoie la valeur de la clé `data` d'un corps de succès `{ "data": ... }`. Si `body` n'est pas un objet JSON ou si `data` est absent, renvoie `null`.

Le client HTTP concret, l'envoi du jeton et la gestion des erreurs réseau appartiennent à la fonctionnalité 02. La fonctionnalité 01 ne livre que ces types de lecture.

### 4. Cadre d'architecture (règles, sans code)

Ces règles viennent de `architecture-context.md` et `code-standards.md`. Elles s'appliquent à toutes les fonctionnalités :

- Sens des appels : `écran → provider → repository → client HTTP de lib/core/`. Aucun widget n'appelle l'API.
- Aucune règle métier ni vérification de droits dans Flutter : Laravel décide, Flutter affiche.
- Le jeton est lu et écrit uniquement dans `lib/core/`, via `flutter_secure_storage`.
- Chaque réponse de l'API est convertie en objet typé (`fromJson`) avant usage. Pas de `dynamic`.
- Fichiers en `snake_case`, classes en `UpperCamelCase`, null safety.
- Aucune couleur, taille ou police en dur dans un widget.
- Invariants de l'API que Flutter ne doit pas contredire :
  1. Seuls les cours `publie` apparaissent dans le catalogue, la recherche et les filtres.
  2. Une seule inscription active par `(utilisateur, cours)`.
  3. La complétion module/cours se déduit des leçons actives terminées ; elle n'est pas stockée.
  4. Aucune route ne renvoie la progression individuelle d'un apprenant à un autre utilisateur.
  5. La publication exige au moins un `CoursInstructeur`.
  6. Un cours brouillon ou retiré répond `404` à qui n'en est pas propriétaire.
  7. Les erreurs ont la forme `{ "message": "...", "errors": { "champ": ["..."] } }`.

### 5. Modèle de données

Le modèle de données reste décrit par `data-model.md` (12 tables, v2.3). La fonctionnalité 01 ne le recopie pas et ne le modifie pas. Aucune migration n'est créée dans ce dépôt : elles vivent dans le second dépôt `elearning_api` (décision Q1).

## Périmètre inclus

- Création de l'arborescence `lib/core`, `lib/features/*`, `lib/shared`, `test/core/network`.
- `lib/core/config/app_config.dart`.
- `lib/core/network/api_envelope.dart` (`ApiError`, `extractData`).
- Tests unitaires de `ApiError.fromJson` et `extractData`.

## Périmètre exclu

- Thème, couleurs, polices, composants partagés, navigation (`go_router`), client HTTP, stockage du jeton, dépendances Riverpod et autres : fonctionnalité 02.
- Tous les écrans : fonctionnalités 02 à 10.
- Code Laravel, migrations, modèles Eloquent, routes de l'API : dans le second dépôt `elearning_api` (décision Q1).
- Modification de `data-model.md`, du canvas, de `project-overview.md` ou des maquettes.
- Suppression de l'écran « Hello World ! » et du paquet `material_ui` dans `lib/main.dart` et `pubspec.yaml` : fonctionnalité 02 (décision Q3).

## Fichiers et dossiers concernés

Créés :

- `lib/core/config/app_config.dart`
- `lib/core/network/api_envelope.dart`
- `test/core/network/api_envelope_test.dart`
- `lib/core/.gitkeep`, `lib/core/config/.gitkeep`, `lib/shared/.gitkeep`
- `lib/features/auth/.gitkeep`, `catalogue/.gitkeep`, `mon_apprentissage/.gitkeep`, `instructeur/.gitkeep`, `organisation/.gitkeep`

Non modifiés par cette fonctionnalité : `pubspec.yaml` (aucune dépendance ajoutée), `lib/main.dart`.

## Fichiers protégés ou partagés

- Protégés (lecture seule, ne pas modifier) : `project-overview.md`, `stitch_plateforme_e_learning_mobile/`, `modele-donnees-elearning.canvas`, `pubspec.lock`, `data-model.md` sans validation.
- Partagés avec les autres groupes, donc stables après 01 : l'arborescence `lib/`, `app_config.dart`, `api_envelope.dart`.
- Tout changement futur de `ApiError` ou `extractData` doit être signalé comme contrat partagé.

## Règles métier

Aucune règle métier dans cette fonctionnalité. Les règles de l'API sont celles de `architecture-context.md` (8 invariants) et de `data-model.md` (contraintes applicatives).

## États chargement, erreur, contenu vide

La fonctionnalité 01 ne crée aucun écran. Elle définit les cas de l'enveloppe :

- **Succès** : `{ "data": ... }` → `extractData` renvoie la valeur.
- **Succès sans `data`** ou corps non JSON → `extractData` renvoie `null`.
- **Erreur** : `{ "message": "...", "errors": { "champ": ["..."] } }` → `ApiError` avec message et champs.
- **Erreur sans `message`** → message générique « Une erreur est survenue. ».
- **Erreur sans `errors`** → `errors` vide.

## Critères de validation

1. `flutter analyze` passe sans avertissement.
2. `flutter test` passe.
3. L'arborescence est conforme à `architecture-context.md` (`lib/core`, `lib/features/{auth,catalogue,mon_apprentissage,instructeur,organisation}`, `lib/shared`).
4. Aucune URL d'API n'est écrite en dur hors de `app_config.dart`.
5. Aucune dépendance ajoutée dans `pubspec.yaml` pour cette fonctionnalité.
6. Un seul fichier de configuration : la valeur par défaut et la surcharge `--dart-define` fonctionnent.
7. Le contrat d'erreur et le contrat de succès correspondent à `code-standards.md`.

## Tests attendus

`test/core/network/api_envelope_test.dart`, tests unitaires uniquement :

- `extractData` sur `{ "data": { "id": 1 } }` renvoie la map.
- `extractData` sur un corps sans `data`, sur `null` et sur une chaîne renvoie `null`.
- `ApiError.fromJson` sur un message et des champs valides.
- `ApiError.fromJson` sans `message` renvoie le message générique.
- `ApiError.fromJson` sans `errors`, ou avec une valeur qui n'est pas une liste, ne lève pas d'exception.
- `AppConfig.apiBaseUrl` contient `/api/v1` par défaut.

## Décisions du propriétaire du dépôt (23 décembre 2026)

- **Q1 — Emplacement de l'API Laravel** : second dépôt `elearning_api`. Ce dépôt ne contient que l'application Flutter.
- **Q2 — Adresse par défaut** : `http://127.0.0.1:8000/api/v1`, surcharge avec `--dart-define=API_BASE_URL=...` (émulateur Android : `http://10.0.2.2:8000/api/v1`).
- **Q3 — Paquet `material_ui`** : en 02, remplacer par `package:flutter/material.dart` et retirer `material_ui` de `pubspec.yaml`.
- **Q4 — Bordure de l'enveloppe** : `ApiError` et `extractData` restent dans la fonctionnalité 01, dans `lib/core/network/api_envelope.dart`, comme contrat partagé. Le client HTTP de 02 les utilise.

Aucune question ouverte restante pour la fonctionnalité 01.
