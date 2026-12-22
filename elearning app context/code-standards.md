# Code Standards

## General

- Garder des modules petits, avec un seul rôle.
- Corriger la cause d'un problème, ne pas empiler des contournements.
- Ne pas mélanger écran, appel réseau et règle métier dans un même fichier.
- Ne pas inventer de comportement : tout vient de `project-overview.md` et `architecture.md`. Une règle absente est notée comme question ouverte dans `progress-tracker.md`.
- Les noms de tables, colonnes et statuts suivent `data-model.md` (snake_case, sans accents).

## Dart (Flutter)

- Null safety obligatoire ; `flutter analyze` doit passer sans avertissement (`flutter_lints` activé).
- Éviter `dynamic` : utiliser des classes typées.
- Toute réponse de l'API est convertie en objet typé (`fromJson`) à la frontière, avant d'être utilisée dans l'app.
- Fichiers en `snake_case`, classes en `UpperCamelCase`.

## Flutter

- Gestion d'état : Riverpod. Un écran lit un état et affiche ; il ne contient aucune règle métier.
- Widgets sans état par défaut ; n'ajouter un état local que pour de l'interaction pure (champ de saisie, animation).
- Aucun widget n'appelle l'API directement : écran → provider → repository → client HTTP de `lib/core/`.
- Navigation avec `go_router`.
- Chaque écran gère ses trois états : chargement, erreur, vide.
- Le jeton de connexion n'est lu et écrit que par `lib/core/`, uniquement via `flutter_secure_storage`.

## Laravel (PHP)

- PHP 8.2 ou plus, `declare(strict_types=1);` dans chaque fichier.
- Un contrôleur fait trois choses : valider (Form Request), appeler un service, renvoyer une Resource.
- Les règles métier vivent dans `app/Services/`, jamais dans un contrôleur ni dans un modèle.
- Toute opération qui écrit dans plusieurs tables s'exécute dans `DB::transaction`.
- Les droits se vérifient avec des Policies, avant toute écriture.
- Ne jamais renvoyer un modèle Eloquent brut : passer par une API Resource.
- Charger les relations à l'avance (`with`) pour éviter les requêtes répétées.
- Le mot de passe est haché et caché (`$hidden`) ; il ne sort jamais dans une réponse.
- Un changement de base passe par une nouvelle migration ; ne jamais modifier une migration déjà appliquée.

## Styling

- Aucune couleur, taille ou police écrite en dur dans un widget : tout vient du thème (`ThemeData`, `ColorScheme`) défini selon `ui-context.md`.
- Les espacements et rayons suivent l'échelle de `ui-context.md`.

## API Routes

- Préfixe `/api/v1`, ressources au pluriel, noms du modèle (`cours`, `modules`, `lecons`, `inscriptions`, `commentaires`).
- Valider et nettoyer l'entrée avant toute logique.
- Vérifier l'authentification et les droits avant toute écriture.
- Codes HTTP : `200`/`201` succès, `401` non connecté, `403` interdit, `404` introuvable, `422` données invalides.
- Un cours brouillon ou retiré répond `404` à tout utilisateur qui n'en est pas propriétaire.
- Forme des réponses :
    - succès : `{ "data": ... }`
    - erreur : `{ "message": "...", "errors": { "champ": ["..."] } }`

## Data and Storage

- Toutes les données sont dans MySQL ; aucun fichier n'est stocké au MVP.
- Le schéma suit `data-model.md`. Tout changement de table ou de colonne commence par mettre ce fichier à jour, puis par une nouvelle migration.
- Dates enregistrées en UTC.
- Pas de suppression physique : utiliser `desinscrit_le`, `retire_le` et les statuts prévus par le modèle.
- Les valeurs dérivées (complétion, note moyenne, statistiques) se calculent par requête et ne sont jamais stockées.
- Ne pas mettre de contenu volumineux dans la base : `Lecon.contenu` contient du texte court ou une URL.

## Tests

- Chaque invariant de `architecture.md` a au moins un test Laravel (`php artisan test`).
- Côté Flutter, tester la logique des providers et la conversion JSON ; les tests d'écran ne sont pas obligatoires au MVP.

## File Organization

- `lib/core/` — client HTTP, jeton, configuration, thème.
- `lib/features/<nom>/` — écrans, providers et repositories d'une fonctionnalité (`auth`, `catalogue`, `mon_apprentissage`, `instructeur`, `organisation`).
- `lib/shared/` — widgets réutilisés par plusieurs fonctionnalités.
- `app/Http/Controllers/Api/`, `app/Http/Requests/`, `app/Http/Resources/` — entrée et sortie de l'API.
- `app/Policies/` — droits d'accès.
- `app/Services/` — règles métier.
- `app/Models/` et `database/migrations/` — tables et relations.
- `tests/Feature/` — un fichier de test par fonctionnalité de l'API.
