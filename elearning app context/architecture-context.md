# Architecture Context

## Stack

|Layer|Technology|Role|
|---|---|---|
|Mobile app|Flutter (Dart)|Écrans, navigation, appels HTTP à l'API ; aucune règle de sécurité|
|API|Laravel (PHP), REST JSON|Règles métier, autorisations, validation, accès à la base|
|Auth|Laravel Sanctum (tokens d'API)|Connexion email + mot de passe, jeton par appareil, déconnexion|
|Database|MySQL 8.0+|Stockage des 12 tables du modèle v2.3|
|Token storage|flutter_secure_storage|Conservation du jeton sur le téléphone|

Projet scolaire : tout tourne en local (API + MySQL). Pas de déploiement, pas de stockage de fichiers au MVP.

## System Boundaries

- `lib/core/` (Flutter) — client HTTP, lecture/écriture du jeton, configuration, gestion des erreurs réseau.
- `lib/features/` (Flutter) — un dossier par fonctionnalité : `auth`, `catalogue`, `mon_apprentissage`, `instructeur`, `organisation`. Chacun possède ses écrans et ses appels API. Il n'y a aucune règle métier côté Flutter, uniquement de l'affichage.
- `routes/api.php` + `app/Http/Controllers/` (Laravel) — reçoivent la requête, appellent un service, renvoient une réponse. Pas de logique métier dans un contrôleur.
- `app/Http/Requests/` (Laravel) — validation de toute entrée avant que la logique ne s'exécute.
- `app/Policies/` (Laravel) — qui a le droit de faire quoi (propriétaire d'un cours, admin d'organisation, apprenant inscrit).
- `app/Services/` (Laravel) — règles métier : inscription, progression et reprise, retrait programmé, publication, statistiques agrégées, création des `MiseAjour`.
- `app/Models/` + `database/migrations/` (Laravel) — les 12 tables, leurs relations et leurs contraintes, telles que définies dans `data-model.md`.

## Storage Model

- **MySQL** : toutes les données (utilisateurs, éditeurs, organisations, profils, cours, modules, leçons, inscriptions, progression, commentaires, mises à jour).
- **Fichiers et vidéos** : rien n'est stocké pour l'instant. `Lecon.contenu` contient du texte ou l'URL d'une vidéo hébergée ailleurs. Aucun envoi de fichier depuis l'app.
- **Jeton de connexion** : stocké uniquement sur le téléphone (stockage sécurisé), jamais dans la base côté app.
- **Schéma** : les 12 tables, leurs colonnes, relations et contraintes sont définies dans `data-model.md`, qui est la référence unique. Ce fichier ne les répète pas.
- **MySQL 8.0.16 ou plus** est requis. Le modèle étant pensé pour PostgreSQL, ses adaptations (colonne `JSON`, unicités partielles par colonne générée) sont décrites dans `data-model.md`.
- Les contraintes « triggers » de la spec sont appliquées dans les services Laravel, dans une transaction, et non par des triggers SQL.

## Auth and Access Model

- Chaque utilisateur s'inscrit et se connecte par email + mot de passe ; l'API renvoie un jeton Sanctum que l'app joint à chaque requête. La déconnexion révoque le jeton.
- Le catalogue, la recherche et la fiche d'un cours publié sont publics (sans jeton). Tout le reste exige un jeton.
- Il n'y a pas de colonne « rôle ». Le rôle se déduit : admin d'organisation si l'utilisateur est `Organisation.admin_utilisateur_id` ; instructeur indépendant s'il a un `ProfilInstructeur` de type `independant` ; sinon apprenant. Les deux premiers rôles sont exclusifs.
- Chaque cours appartient à un `Editeur`. Seul le propriétaire de cet éditeur (l'indépendant ou l'admin de l'organisation) peut modifier le cours, ses modules et ses leçons.
- La progression d'un apprenant n'est lisible que par lui. Instructeurs et organisations reçoivent uniquement des statistiques agrégées.

## Invariants

1. Toute vérification de droits est faite par Laravel. Flutter peut masquer un bouton, mais ne protège rien.
2. Seuls les cours au statut `publie` apparaissent dans le catalogue, la recherche et les filtres, et seuls eux acceptent de nouvelles inscriptions.
3. Aucune route ne renvoie la progression individuelle d'un apprenant à un autre utilisateur ; les statistiques instructeur et organisation sont calculées en agrégat.
4. Un cours passe à `publie` seulement s'il a au moins un `CoursInstructeur`.
5. Il existe au plus une inscription active par `(utilisateur, cours)` ; se désinscrire clôture l'inscription et se réinscrire en crée une nouvelle, vierge.
6. La complétion d'un module ou d'un cours se calcule à partir des leçons actives terminées ; elle n'est jamais stockée.
7. Toute modification de contenu crée une `MiseAjour` dans la même transaction que la modification.
8. Une opération qui touche plusieurs tables (publication, retrait permanent, création d'organisation) s'exécute dans une seule transaction.