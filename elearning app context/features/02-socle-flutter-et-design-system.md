# 02 — Socle Flutter et design system

- **Groupe** : A — Architecture et fondations
- **Statut** : Validée par le propriétaire du dépôt (23 décembre 2026)
- **Dépend de** : 01 (arborescence, `AppConfig`, `ApiError`, `extractData`)
- **Prérequis pour** : 03 à 11
- **Branche** : `feature/02-socle-flutter-et-design-system`

## Documents de contexte lus

`architecture-context.md`, `code-standards.md`, `ui-context.md`, `ai-workflow-rules.md`, `onboard.md`, `progress-tracker.md`, `stitch_plateforme_e_learning_mobile/formaflow_design_system.md`, maquettes `catalogue_des_cours/` (capture et `code.html`) et `connexion_et_inscription/code.html`, `pubspec.yaml`, `lib/main.dart`, fiche 01.

## État de départ constaté

- 01 est terminée : `lib/core/config/app_config.dart`, `lib/core/network/api_envelope.dart`, arborescence `lib/core`, `lib/features/*`, `lib/shared`, `test/core/network`.
- `pubspec.yaml` contient seulement `flutter`, `material_ui: ^1.1.0`, `flutter_test`, `flutter_lints`. Pas encore de Riverpod, `go_router`, `http`, `flutter_secure_storage`, `google_fonts`, `material_symbols_icons`.
- `lib/main.dart` affiche « Hello World ! » avec `package:material_ui/material_ui.dart`.
- Aucun thème, aucun composant partagé, aucun client HTTP, aucun stockage de jeton.
- Les maquettes sont en thème sombre ; le design system prévoit aussi le thème clair. L'app suit le réglage du téléphone (`ThemeMode.system`).

## Objectif

Poser le socle commun à toutes les fonctionnalités côté Flutter :

1. remplacer `material_ui` par le Material 3 standard de Flutter et charger les dépendances validées ;
2. construire le thème FormaFlow (sombre et clair) : couleurs, typographie, espacements, rayons, mouvement ;
3. poser la navigation `go_router` et la barre de navigation flottante à 4 onglets ;
4. créer les composants partagés de `ui-context.md` ;
5. créer le client HTTP (jeton, enveloppe JSON, erreurs typées) et le stockage sécurisé du jeton ;
6. remplacer l'écran « Hello World ! » par une coquille d'application qui lance le routeur et le thème.

Aucun écran métier (connexion, catalogue réel, etc.) n'est créé ici : ils arrivent en 03 à 11.

## Comportement attendu

### 1. Dépendances (`pubspec.yaml`)

Conserver `material_ui` : avec Flutter 3.50, `package:flutter/material.dart` est déprécié au profit de `package:material_ui/material_ui.dart` (constaté avec `flutter analyze`, décision Q3 révisée). Ajouter :

| Paquet | Rôle |
|---|---|
| `flutter_riverpod` | gestion d'état (`ProviderScope` dans `main.dart`) |
| `go_router` | navigation |
| `http` | client HTTP |
| `flutter_secure_storage` | jeton de connexion |
| `google_fonts` | polices Instrument Sans, Alata, Source Code Pro |
| `material_symbols_icons` | icônes Material Symbols Outlined |
| `material_ui` (déjà présent, conservé) | Material 3 standard de Flutter 3.50 |

Versions : dernière version compatible avec Dart 3.14, résolue par `flutter pub add`. Aucune autre dépendance (pas de génération de code : pas de `build_runner`, `riverpod_generator`, `freezed`).

### 2. Thème — `lib/core/theme/`

- **`app_colors.dart`** : `AppColors` en `ThemeExtension<AppColors>`, avec les jetons hors Material de `ui-context.md` :

| Jeton | Valeur |
|---|---|
| `accent` | `#DDF247` |
| `onAccent` | `#1A1E00` |
| `success` | `#4ADE80` |
| `onSuccess` | `#052E16` |
| `warning` | `#F59E0B` |
| `onWarning` | `#1A1200` |
| `warningContainer` | `#3B2806` |
| `onWarningContainer` | `#FDE68A` |

  Accès par une méthode d'extension `context.appColors`. Les valeurs sont les mêmes en sombre et en clair.

- **`app_tokens.dart`** : constantes d'espacement, de rayon et de mouvement, tirées de `ui-context.md` et de `formaflow_design_system.md` :
  - `AppSpacing` : 4, 8, 16, 24, 32, `pageMargin = 20`, `section = 28`, `cardPadding = 16`.
  - `AppRadius` : `sm = 8`, `field = 12`, `md = 16`, `card = 20`, `xl = 24`, pilule (`9999`).
  - `AppMotion` : `stateChange = 120 ms` (`easeOut`), `surfaceEnter = 220 ms` (`cubic-bezier(0.2, 0, 0, 1)`).

- **`app_theme.dart`** : `AppTheme.dark` et `AppTheme.light` (`ThemeData`, Material 3).
  - `ColorScheme` construit avec les rôles exacts de `ui-context.md` (sombre : `surface #13140A`, `surfaceContainer #1F2015`, `surfaceContainerHigh #2A2B1F`, `surfaceContainerHighest #35362A`, `primary #D9EE43`, `onPrimary #1A1E00`, `onSurface #E4E3D2`, `onSurfaceVariant #C7C8AE`, `outlineVariant #464835`, `error #FFB4AB` ; clair : `surface #FBFAE8`, `surfaceContainer #F0EFDD`, `surfaceContainerHigh #EAE9D7`, `surfaceContainerHighest #E4E3D2`, `primary #596400`, `onPrimary #FFFFFF`, `onSurface #1B1C12`, `onSurfaceVariant #464835`, `outlineVariant #C7C8AE`, `error #BA1A1A`). Les autres rôles (`secondary`, `tertiary`, conteneurs, `outline`, `inverse*`, `surfaceContainerLow*`, `surfaceDim`, `surfaceBright`, `errorContainer`) reprennent les valeurs du design system, sans sens métier.
  - `textTheme` avec les 10 styles de `ui-context.md` (`displayLarge` 28/34 700, `headlineLarge` 24/30 700, `headlineMedium` 20/26 600, `titleLarge` 18/24 600, `titleMedium` 16/22 600 en Instrument Sans ; `bodyLarge` 16/24 400, `bodyMedium` 14/20 400 en Alata ; `labelLarge` 14/18 600, `labelMedium` 12/16 500 en Instrument Sans ; `labelSmall` 12/14 500 en Source Code Pro). Les polices passent par `google_fonts`.
  - `extensions: [AppColors.dark]`.
  - Thème de base : `scaffoldBackgroundColor` = `surface`, pas d'ombre sur les cartes (`elevation: 0`).
  - Aucune couleur, taille ou police en dur dans un widget : tout passe par `Theme.of(context)` ou `context.appColors`.

- **Mouvement** : les widgets utilisent `AppMotion` (`AnimatedContainer` de 120 ms pour un appui ou une puce, `AnimatedFractionallySizedBox` de 220 ms pour la barre de progression). Aucune autre animation.

### 3. Navigation — `lib/core/router/`

- **`app_routes.dart`** : constantes de chemins. Contrat partagé avec 03 à 11 :

| Onglet | Chemin |
|---|---|
| Catalogue | `/catalogue` |
| Cours (Mon apprentissage) | `/mon-apprentissage` |
| Studio | `/studio` |
| Profil | `/profil` |

  Les autres chemins (connexion, fiche cours, lecteur, notifications…) sont définis par les fonctionnalités qui créent les écrans.

- **`app_router.dart`** : `appRouter` (`GoRouter`) avec un `StatefulShellRoute.indexedStack` à 4 branches, une par onglet. Chemin initial : `/catalogue`. Chaque branche pointe pour l'instant sur une page temporaire.

- **`placeholder_page.dart`** : page temporaire unique, affichée par les 4 onglets en attendant 03 à 11. Elle montre le titre de l'écran, un texte « Écran à venir » (état vide avec icône) et utilise le thème. Elle est supprimée au fur et à mesure que les fonctionnalités créent les vrais écrans.

- **Barre de navigation flottante** — `lib/shared/widgets/floating_nav_bar.dart` : pilule à 16 px du bord bas, 4 onglets (`Catalogue` → `explore`, `Cours` → `menu_book`, `Studio` → `co_present`, `Profil` → `person`), libellé sous l'icône, onglet actif en citron (icône, libellé), onglet inactif en `onSurfaceVariant`. La hauteur de contenu garde 96 px de marge en bas.

### 4. Composants partagés — `lib/shared/widgets/`

Chacun est un widget sans état, sans règle métier, stylé par le thème :

| Fichier | Contenu |
|---|---|
| `primary_button.dart` | `PrimaryButton` : pilule citron (`primary`), texte `onPrimary`, libellé + icône facultative (dans un rond `onPrimary` / icône `primary`), états appui (120 ms) et désactivé |
| `secondary_button.dart` | `SecondaryButton` : pilule transparente, bordure `outlineVariant`, texte `onSurface` |
| `round_icon_button.dart` | `RoundIconButton` : bouton rond 40 px, fond `surfaceContainerHigh`, bordure `outlineVariant`, icône 20 px, `tooltip` obligatoire, point citron facultatif (`showDot`) pour les notifications non vues |
| `filter_chip.dart` | `AppFilterChip` : pilule, sélectionnée = fond citron / texte `onPrimary`, sinon fond `surfaceContainer`, bordure et texte `onSurface` ; icône facultative ; passage en 120 ms |
| `status_badge.dart` | `StatusBadge` : pastille `En cours`, `Terminé`, `Non terminé`, `Brouillon`, `Publié`, avec la couleur de sens de `ui-context.md` (terminé/publié = succès, brouillon/non terminé = neutre, en cours = accent) |
| `progress_bar.dart` | `AppProgressBar` : piste `surfaceContainerHigh`, remplissage citron, valeur 0 à 1, animation 220 ms, rayon pilule |
| `warning_card.dart` | `WarningCard` : carte fond `warningContainer`, bordure et icône `warning`, texte `onWarningContainer` (retrait programmé) |
| `course_card.dart` | `CourseCard` : rayon 20, fond `surfaceContainer` ; variante mise en avant : fond citron ; affiche titre, ligne d'info (niveau, durée, note), libellé de l'état ; reçoit uniquement des paramètres d'affichage typés (`String`, éventuellement `num`), sans modèle d'API |
| `floating_nav_bar.dart` | Barre de navigation flottante (voir plus haut) |

Les composants ne sont pas encore montrés dans un écran réel : seule la page temporaire les utilise (barre de navigation et éventuellement un bouton). Les maquettes de chaque écran restent la référence quand 03 à 11 les assemblent.

### 5. Client HTTP — `lib/core/network/`

- **`api_exception.dart`** :
  - `ApiException implements Exception` : `statusCode` (`int`), `message` (`String`), `errors` (`Map<String, List<String>>`), `payload` (`Object?`, la valeur de `data` d'une réponse d'erreur si elle existe).
  - `NetworkException implements Exception` : `message` (erreur sans réponse : serveur absent, DNS, connexion coupée).
  - `ApiException.fromError(int statusCode, Object? body)` s'appuie sur `ApiError.fromJson` de 01.

- **`api_client.dart`** : `ApiClient`, construit avec `http.Client`, une adresse de base (`AppConfig.apiBaseUrl` par défaut) et une fonction `Future<String?> Function()` qui fournit le jeton (aucune dépendance directe au stockage ni à l'auth). Chaque requête a un délai d'expiration de 15 s (`AppConfig.requestTimeout`, décision Q4).
  - Méthodes : `get(path)`, `post(path, body)`, `put(path, body)`, `patch(path, body)`, `delete(path)`.
  - Construit l'URL : `baseUrl` + `/` + `path` (sans double slash).
  - En-têtes : `Accept: application/json`, `Content-Type: application/json` quand il y a un corps, `Authorization: Bearer <jeton>` si un jeton existe.
  - Succès (200, 201) : lit le JSON et renvoie `extractData(corps)` (de 01). Un corps illisible ne lève pas d'exception et renvoie `null` si le statut est un succès sans `data`.
  - Erreur (401, 403, 404, 422, autre 4xx/5xx) : lève `ApiException` avec le statut et `ApiError.fromJson(corps)` (message générique si le corps n'est pas l'enveloppe).
  - Erreur réseau (`ClientException`, `SocketException`) ou délai dépassé (`TimeoutException`, 15 s) : lève `NetworkException`.
  - Le client n'affiche rien et ne déconnecte personne : la déconnexion sur 401 et les messages d'écran appartiennent à 03 et aux écrans.

### 6. Jeton — `lib/core/storage/token_storage.dart`

- Classe `TokenStorage`, seul point d'accès au jeton, via `flutter_secure_storage` (clé `auth_token`).
- Méthodes : `read()`, `write(String token)`, `clear()`.
- Le jeton n'est jamais journalisé, jamais stocké ailleurs (pas de `SharedPreferences`).

### 7. Coquille de l'application — `lib/main.dart`

- `runApp(const ProviderScope(child: ElearningApp()))`.
- `ElearningApp` : `MaterialApp.router`, `theme: AppTheme.light`, `darkTheme: AppTheme.dark`, `themeMode: ThemeMode.system`, `routerConfig: appRouter`, `title: 'FormaFlow'`, locale `fr` (sans dépendance de localisation).
- Tous les fichiers Flutter importent Material par `package:material_ui/material_ui.dart` (et jamais par `package:flutter/material.dart`, déprécié).
- L'écran « Hello World ! » est supprimé.

## Périmètre inclus

- `pubspec.yaml` : conservation de `material_ui`, ajout des 6 dépendances validées (décision Q1).
- `lib/main.dart` : coquille Riverpod + `MaterialApp.router`.
- `lib/core/theme/` : `app_colors.dart`, `app_tokens.dart`, `app_theme.dart`.
- `lib/core/router/` : `app_routes.dart`, `app_router.dart`, `placeholder_page.dart`.
- `lib/core/network/` : `api_exception.dart`, `api_client.dart`.
- `lib/core/storage/token_storage.dart`.
- `lib/shared/widgets/` : les 9 composants listés.
- Tests unitaires du thème, du client HTTP et du stockage du jeton (avec doublures).
- Suppression des `.gitkeep` des dossiers qui contiennent maintenant des fichiers.

## Périmètre exclu

- Écrans métier et formulaires : 03 à 11.
- Providers et repositories métier, modèles d'API (`Cours`, `Lecon`, `Utilisateur`…) : 04 à 11.
- Routes des écrans hors barre d'onglets : définies par les fonctionnalités qui les créent.
- Intercepteur 401, garde de connexion (`redirect`), restauration de session : 03.
- API Laravel : second dépôt `elearning_api`.
- Modification de `api_envelope.dart` (contrat partagé de 01), de `pubspec.lock` à la main, des maquettes, de `data-model.md`, du canvas, de `project-overview.md`.

## Dépendances

- Dépend de 01 (terminée) : arborescence, `AppConfig.apiBaseUrl`, `ApiError`, `extractData`.
- Toutes les fonctionnalités 03 à 11 dépendent de 02 : routes, thème, composants, `ApiClient`, `TokenStorage`.
- Le client HTTP ne dépend pas de 03 : `ApiClient` reçoit la lecture du jeton par une fonction. 03 câble le `TokenStorage` dans le `ApiClient` de son choix (provider).

## Fichiers et dossiers concernés

Créés :

- `lib/core/theme/app_colors.dart`, `app_tokens.dart`, `app_theme.dart`
- `lib/core/router/app_routes.dart`, `app_router.dart`, `placeholder_page.dart`
- `lib/core/network/api_exception.dart`, `api_client.dart`
- `lib/core/storage/token_storage.dart`
- `lib/shared/widgets/primary_button.dart`, `secondary_button.dart`, `round_icon_button.dart`, `filter_chip.dart`, `status_badge.dart`, `progress_bar.dart`, `warning_card.dart`, `course_card.dart`, `floating_nav_bar.dart`
- `test/core/theme/app_theme_test.dart`
- `test/core/network/api_client_test.dart`
- `test/core/storage/token_storage_test.dart`

Modifiés :

- `pubspec.yaml` (dépendances), `pubspec.lock` (mis à jour par `flutter pub get`, pas à la main)
- `lib/main.dart`
- `lib/core/config/app_config.dart` (ajout de `requestTimeout = 15 s`, décision Q4)

Supprimés : `lib/shared/.gitkeep`, `lib/core/.gitkeep` (les dossiers ne sont plus vides).

Non modifiés : `lib/core/network/api_envelope.dart`, `test/core/network/api_envelope_test.dart`, `analysis_options.yaml`.

## Fichiers protégés ou partagés

- Protégés (lecture seule) : `project-overview.md`, `stitch_plateforme_e_learning_mobile/`, `modele-donnees-elearning.canvas`, `pubspec.lock` (généré), `.env` (absent), `data-model.md` sans validation.
- Partagés avec les autres groupes, donc stables après 02 :
  - `AppConfig.apiBaseUrl`, `ApiError`, `extractData` (01) ;
  - `AppRoutes` (chemins des 4 onglets) ;
  - `appRouter` ;
  - signatures de `ApiClient`, `ApiException`, `NetworkException`, `TokenStorage` ;
  - `AppTheme`, `AppColors`, `AppSpacing`, `AppRadius`, `AppMotion` ;
  - noms et paramètres des composants de `lib/shared/widgets/`.
- Tout changement futur de ces contrats doit être signalé comme contrat partagé.

## Règles métier

Aucune règle métier dans Flutter. Rappels de `architecture-context.md` et `code-standards.md` :

- Aucun widget n'appelle l'API directement : plus tard `écran → provider → repository → ApiClient`.
- Toute vérification de droits est faite par Laravel ; Flutter peut seulement masquer un bouton.
- Le jeton est lu et écrit uniquement dans `lib/core/`, via `flutter_secure_storage`.
- Aucune couleur, taille ou police en dur dans un widget.
- Tout texte d'interface est en français (`ui-context.md`).

## États chargement, erreur, contenu vide

La fonctionnalité 02 ne crée aucun écran métier. Elle fixe les états communs :

- **Chargement** : chaque écran métier l'affichera (indicateur ou squelette) ; 02 ne fournit pas encore de widget de chargement.
- **Erreur** : `ApiClient` lève `ApiException` (réponse d'erreur de l'API) ou `NetworkException` (pas de réponse). L'affichage appartient aux écrans.
- **Contenu vide** : la page temporaire de 02 montre l'état vide de référence (icône + « Écran à venir »).
- **Jeton absent** : `ApiClient` envoie la requête sans en-tête `Authorization`.
- **Aucun texte en dur techniquement requis** hors textes de la page temporaire et des composants (`En cours`, etc., venus de `ui-context.md`).

## Critères de validation

1. `flutter analyze` passe sans avertissement.
2. `flutter test` passe (tests de 01 inclus).
3. `package:flutter/material.dart` n'apparaît plus dans `lib/` ni dans `test/` ; tous les imports Material passent par `package:material_ui/material_ui.dart`.
4. `AppTheme.dark` et `AppTheme.light` exposent les rôles de couleur et les 10 styles de texte de `ui-context.md` ; `AppColors` est présent dans les extensions.
5. Aucune couleur hexadécimale dans `lib/shared/` ni dans `lib/features/`.
6. `appRouter` démarre sur `/catalogue` et les 4 onglets changent de page via la barre flottante.
7. `ApiClient` joint le jeton quand il existe, lit `{ "data": ... }`, et lève `ApiException` (avec `errors` par champ pour 422) ou `NetworkException`.
8. `TokenStorage` écrit, lit et efface la clé `auth_token` via `flutter_secure_storage`.
9. Les 6 dépendances validées sont les seules ajoutées.
10. `lib/core/network/api_envelope.dart` est inchangé ; `app_config.dart` reçoit seulement `requestTimeout` (15 s).

## Tests attendus

Tests unitaires uniquement (pas de test d'écran, `code-standards.md`) :

- **`test/core/theme/app_theme_test.dart`**
  - les couleurs clés de `ColorScheme` en sombre et en clair correspondent à `ui-context.md` (`surface`, `primary`, `onPrimary`, `error`, `outlineVariant`) ;
  - `AppColors` est lue depuis l'extension du thème ;
  - les 10 styles de `textTheme` ont la bonne taille et la bonne graisse.
- **`test/core/network/api_client_test.dart`** (avec un `http.Client` simulé et une fonction de jeton de test)
  - `get` sur succès renvoie la valeur de `data` ;
  - `post` envoie le corps JSON et le `Content-Type` ;
  - en-tête `Authorization: Bearer ...` présent avec jeton, absent sans jeton ;
  - 422 lève `ApiException` avec `statusCode`, `message` et `errors` par champ ;
  - 404 avec corps vide lève `ApiException` avec le message générique ;
  - une erreur réseau lève `NetworkException` ;
  - une réponse 200 sans `data` renvoie `null`.
- **`test/core/storage/token_storage_test.dart`** (avec une doublure de `FlutterSecureStorage` ou les valeurs simulées du paquet)
  - `write` puis `read` renvoie le jeton ;
  - `clear` efface le jeton ;
  - la clé utilisée est `auth_token`.

Note pour les tests : `google_fonts` ne doit pas faire d'appel réseau en test. Prévoir `GoogleFonts.config.allowRuntimeFetching = false` dans les tests de thème (ou une configuration de test équivalente).

## Décisions du propriétaire du dépôt (23 décembre 2026)

- **Q1 — Dépendances** : ajout de `flutter_riverpod`, `go_router`, `http`, `flutter_secure_storage`, `google_fonts`, `material_symbols_icons`. Pas de génération de code.
- **Q3 révisée — Paquet Material** : `material_ui` est conservé. Avec Flutter 3.50, `package:flutter/material.dart` est déprécié (« Use package:material_ui/material_ui.dart instead »). Tous les imports Material passent donc par `package:material_ui/material_ui.dart`.
- **Q2 — Carte de cours** : `CourseCard` est créée dès 02 avec des paramètres d'affichage simples (titre, niveau, durée, note, état, variante), sans modèle d'API.
- **Q3 — Pages temporaires** : les 4 onglets ouvrent une page temporaire « Écran à venir », remplacée par les vrais écrans en 03 à 11. Ce ne sont pas des écrans métier.
- **Q4 — Délai du client HTTP** : 15 s par requête, constante `AppConfig.requestTimeout`, `TimeoutException` convertie en `NetworkException`.
- **Q5 — Déconnexion sur 401** : `ApiClient` lève seulement `ApiException(401)` ; la déconnexion et la redirection vers la connexion sont faites en 03.

Aucune question ouverte restante pour la fonctionnalité 02.
