# FormaFlow — Cahier des charges

**Membres du groupe**

- Sossou A. Credel
- AZIFAN Miguel
- OGOUDJOBI Maxime
- SANOUSSI Kamal Deen

## 1. Introduction et contexte

### 1.1 Problème

Les apprenants ont besoin d'un accès mobile simple à un apprentissage structuré en cours, modules et leçons. Sans un suivi fiable et personnel de la progression, ils perdent le fil et doivent reprendre le contenu manuellement. De leur côté, les instructeurs indépendants et les organisations n'ont pas d'espace autonome pour gérer leurs cours, leurs instructeurs et leurs statistiques.

### 1.2 Solution proposée

**FormaFlow** est une application mobile d'e-learning en français. L'application mobile Flutter s'appuie sur une API REST Laravel (dépôt séparé `elearning_api`) et une base de données MySQL (modèle v2.3 à 12 tables).

Un apprenant consulte un catalogue public de cours publiés, s'inscrit à un cours, lit les leçons, marque sa progression et reprend exactement là où il s'était arrêté. Il peut aussi commenter les cours publiés et attribuer une note unique après complétion. Un instructeur indépendant ou une organisation dispose à terme d'un espace de gestion de ses cours et de statistiques **agrégées** uniquement.

### 1.3 Objectifs

- Rendre 100 % des cours publiés accessibles via le catalogue, des filtres (langue, niveau, tags, durée) et une recherche par mots-clés. Aucun cours brouillon ou retiré n'apparaît publiquement.
- Garantir une progression fiable, personnelle et reprenable : reprise sur la première leçon active suivant la dernière leçon terminée par ordre, et recalcul exact de la complétion module/cours après ajout ou retrait de leçon.
- Maîtriser le cycle de vie du contenu : `brouillon → publié → retiré` (temporaire ou permanent), avec retrait programmé notifié in-app, progression conservée puis restaurée en cas de retrait temporaire, et réinscription obligatoire en cas de retrait permanent.
- Offrir aux instructeurs indépendants et aux organisations un espace autonome de gestion (cours, modules, leçons, instructeurs de l'organisation) et de statistiques **agrégées** sur les cours publiés.
- Permettre le feedback apprenant : commentaires multiples publics sur les cours publiés et note unique par inscription après complétion.

## 2. Étude des besoins

### 2.1 Acteurs et rôles

| Rôle | Accès | Périmètre |
|---|---|---|
| Apprenant | Mobile + API | Catalogue public, ses inscriptions, sa progression personnelle, ses commentaires et sa note |
| Instructeur indépendant | Mobile + API | Ses propres cours, modules et leçons ; statistiques agrégées de ses cours publiés |
| Admin d'organisation | Mobile + API | Les cours, instructeurs non-acteurs et statistiques agrégées de son organisation |

Règles de rôle :

- Aucune colonne `role` en base. Le rôle se déduit : admin d'organisation si l'utilisateur est `Organisation.admin_utilisateur_id` ; instructeur indépendant s'il a un `ProfilInstructeur` de type `independant` ; sinon apprenant.
- Instructeur indépendant et admin d'organisation sont mutuellement exclusifs.
- L'admin d'organisation est unique et une organisation est unique par admin.
- Les instructeurs d'une organisation sont des non-acteurs : des profils sans compte, affichés sur les cours.
- La progression individuelle d'un apprenant n'est lisible que par lui. Instructeurs et organisations ne reçoivent que des statistiques agrégées.

### 2.2 Besoins fonctionnels (MoSCoW)

| ID | Besoin | Acteur | Priorité | Statut |
|---|---|---|---|---|
| BF-01 | Architecture, modèle de données v2.3 (12 tables) et contrat JSON de l'API | Équipe | Must | Fait — 01 |
| BF-02 | Socle Flutter : thème FormaFlow, navigation à 4 onglets, composants partagés, client HTTP, stockage sécurisé du jeton | Équipe | Must | Fait — 02 |
| BF-03 | Inscription, connexion, déconnexion, profil et objectif journalier (leçons/jour) | Tous | Must | Fait — 03 |
| BF-04 | Catalogue public des cours publiés, filtres (langue, niveau, tags, durée) et recherche par mots-clés | Public | Must | Fait — 04 |
| BF-05 | Fiche cours : programme actif, instructeurs (retirés inclus), note moyenne, commentaires publics, alerte de retrait programmé | Public | Must | Fait — 04 |
| BF-06 | Inscription à un cours publié, désinscription (perte de progression), réinscription (nouvelle inscription vierge) | Apprenant | Must | Fait — 05 |
| BF-07 | Espace « Mon apprentissage » : cours inscrits, statuts (`en_cours`, `termine`, `non_termine`), filtres et accès direct | Apprenant | Must | Fait — 05 |
| BF-08 | Lecture des leçons (texte ou URL vidéo), marquage terminé, complétion dérivée, reprise à la première leçon active non terminée | Apprenant | Must | Fait — 06 |
| BF-09 | Commentaires multiples (cours, module ou leçon) et note unique (1 à 5) après complétion du cours, modifiable tant que l'inscription est active | Apprenant | Must | Fait — 07 |
| BF-10 | Espace instructeur indépendant : gestion des cours, modules et leçons, publication, retrait, feedbacks et statistiques agrégées | Instructeur indépendant | Must | À faire — 08 |
| BF-11 | Espace organisation : création d'organisation, admin unique, instructeurs non-acteurs, affectation aux cours, statistiques agrégées | Admin d'organisation | Must | À faire — 09 |
| BF-12 | Notifications in-app dérivées des `MiseAjour`, marquage « vu », retrait programmé avec alerte préalable | Apprenant / Contenu | Must | À faire — 10 |
| BF-13 | Cycle de vie du contenu à échéance et statistiques agrégées instructeur et organisation | Tous | Must | À faire — 11 |

Hors périmètre du MVP (Won't) : apprentissage hors ligne, monétisation, abonnements et paiements, notifications push, modération et signalement des commentaires, suppression de compte, transfert d'admin, multi-admin d'organisation, cumul admin d'organisation et instructeur indépendant, onboarding dédié, centre de notifications détaillé.

### 2.3 Besoins non fonctionnels

| Catégorie | Exigence |
|---|---|
| Performance | Complétion et moyennes calculées par requête, jamais stockées. Relations chargées à l'avance (`with`). Pagination et rate limiting différés au MVP. |
| Disponibilité | API REST stateless, exécution locale (API + MySQL). Le catalogue, la recherche et la fiche d'un cours publié sont publics ; tout le reste exige un jeton. |
| Portabilité | Fonctionnement local, émulateur Android et réseau local. Adresse API surchargeable avec `--dart-define=API_BASE_URL`. |
| Maintenabilité | Dart avec null safety et `flutter_lints` ; PHP 8.2+ avec `strict_types=1`. Codes standardisés (`fromJson`, `$timestamps = false`, contrôleurs fins, services métier, Policies, API Resources). |
| Accessibilité et interface | Interface en français, thème FormaFlow sombre d'abord avec thème clair aligné sur le réglage du téléphone. Aucune couleur, taille ou police en dur dans un widget. |
| Sécurité | Laravel Sanctum (jeton Bearer), validation par Form Requests, autorisations par Policies, mot de passe haché et caché, jeton conservé seulement dans `flutter_secure_storage`. |
| Tests | Tests Laravel pour chaque invariant (`php artisan test`), tests Flutter de logique des providers et de conversion JSON (`flutter test`), `flutter analyze` sans avertissement. |
| Données | Dates enregistrées en UTC. Pas de suppression physique : statuts et dates de retrait/désinscription. MySQL 8.0.16 ou plus (MariaDB 10.11.16 en local). |

### 2.4 Contraintes et hypothèses

- Projet scolaire : tout tourne en local (API Laravel + MySQL). Pas de déploiement, pas de stockage de fichiers au MVP.
- L'API vit dans un second dépôt `elearning_api` ; le dépôt `elearning_app` reste une application Flutter pure.
- Le schéma de référence est le modèle v2.3 à 12 tables (`data-model.md`).
- `Lecon.contenu` contient un texte court ou une URL de vidéo hébergée ailleurs ; aucun envoi de fichier.
- Le catalogue, la recherche et la fiche d'un cours publié sont publics ; toute autre route exige un jeton Sanctum.
- Les maquettes Stitch de `stitch_plateforme_e_learning_mobile/` sont la référence visuelle ; le design system et le thème priment sur toute valeur écrite en dur.

## 3. Architecture et choix techniques

### 3.1 Architecture générale

```text
┌──────────────────────────────┐   HTTP/JSON (local)   ┌──────────────────────────────┐   SQL   ┌──────────────────┐
│ Application mobile Flutter   │ ◄───────────────────► │ API REST Laravel + Sanctum   │ ◄─────► │ MySQL 8.0+       │
│ Material 3, Riverpod,        │   /api/v1, Bearer     │ Controllers, Form Requests,  │         │ 12 tables (v2.3) │
│ go_router, flutter_secure_   │                       │ Services, Policies, Resources │         │ base `elearning` │
│ storage (jeton Sanctum)      │                       └──────────────────────────────┘         └──────────────────┘
└──────────────────────────────┘
```

L'application mobile n'appelle l'API que via `lib/core/` (client HTTP, stockage du jeton, configuration). Aucune règle de sécurité ni règle métier n'est appliquée côté Flutter : Laravel valide et autorise tout.

### 3.2 Choix technologiques et justification

| Couche | Technologie | Justification |
|---|---|---|
| Application mobile | Flutter (Dart 3.14.4) | Application Android/iOS à partir d'une seule base de code ; écosystème riche et adapté au projet scolaire. |
| Gestion d'état | Riverpod | Providers testables, séparation claire entre écran, état et repository. |
| Navigation | go_router | Navigation déclarative, routeur unique avec coquille à 4 onglets (`StatefulShellRoute`) et routes profondes. |
| Réseau | `http` + `ApiClient` | Client HTTP simple, délai de 15 s configurable, gestion centralisée des erreurs (`ApiException`, `NetworkException`). |
| Jeton | `flutter_secure_storage` | Stockage du jeton Sanctum dans le coffre du téléphone, clé `auth_token`. |
| Interface | Material 3 + thème FormaFlow | Thème unique clair/sombre construit à partir des jetons du design system ; `google_fonts` (Instrument Sans, Alata, Source Code Pro) et `material_symbols_icons`. |
| API | Laravel 13 + Sanctum | Validation, Polices, Services, Resources, transactions et jetons d'API intégrés. |
| Base de données | MySQL 8.0+ (MariaDB 10.11.16 en local) | Stockage relationnel des 12 tables ; colonne `JSON` pour `Cours.tags`, unicités partielles par colonnes générées. |
| Tests | `php artisan test`, `flutter test`, `flutter analyze` | Vérification des invariants côté API et de la logique/JSON côté Flutter ; analyse statique sans avertissement. |

Aucune génération de code n'est utilisée côté Flutter. Les dépendances sont `flutter_riverpod`, `go_router`, `http`, `flutter_secure_storage`, `google_fonts`, `material_symbols_icons` et `material_ui` (imposé par Flutter 3.50, qui déprécie `package:flutter/material.dart`).

### 3.3 Modèle de données — 12 tables (v2.3)

| Entité (modèle) | Table | Clés étrangères | Points clés |
|---|---|---|---|
| Utilisateur | `utilisateurs` | — | `email` unique, `mot_de_passe` haché, `objectif_quotidien_lecons` optionnel, `fuseau_horaire` optionnel, `cree_le`. Aucune colonne rôle. |
| Editeur | `editeurs` | — | `type` : `independant` ou `organisation` ; un éditeur par instructeur indépendant et un par organisation. |
| Organisation | `organisations` | `editeur_id` → Editeur (UQ), `admin_utilisateur_id` → Utilisateur (UQ) | Un seul admin par organisation, une seule organisation par admin. |
| ProfilInstructeur | `profils_instructeurs` | `utilisateur_id` → Utilisateur, `editeur_id` → Editeur | `type_profil` : `independant`, `org_admin`, `org_instructeur` ou `organisation`. `org_instructeur` et `organisation` ont `utilisateur_id` nul (non-acteurs). |
| Cours | `cours` | `editeur_id` → Editeur | `statut` : `brouillon`, `publie` ou `retire` ; `tags` en JSON ; dates de retrait annoncé/prévu/effectif et `retrait_permanent`. Publication exige au moins un `CoursInstructeur`. |
| CoursInstructeur | `cours_instructeurs` | `cours_id` → Cours, `instructeur_id` → ProfilInstructeur | PK composite ; `role` : `createur` ou `instructeur` ; l'instructeur doit appartenir au même éditeur que le cours. |
| Module | `modules` | `cours_id` → Cours | `ordre` unique par cours ; dates de retrait et `retrait_permanent`. |
| Lecon | `lecons` | `module_id` → Module | `type_contenu` : `video` ou `lecture` ; `contenu` texte ou URL ; `ordre` unique par module ; dates de retrait. |
| Inscription | `inscriptions` | `utilisateur_id` → Utilisateur, `cours_id` → Cours | Unicité partielle d'une inscription active (`desinscrit_le` nul) par utilisateur et cours. `note` de 1 à 5, `note_le`, `raison_desinscription` (`utilisateur` ou `retrait_permanent`). |
| ProgressionLecon | `progression_lecons` | `inscription_id` → Inscription, `lecon_id` → Lecon | PK composite ; `terminee_le`. Supprimée à la désinscription. |
| Commentaire | `commentaires` | `inscription_id` → Inscription, `module_id` → Module (optionnel), `lecon_id` → Lecon (optionnel) | `module_id` et `lecon_id` ne sont jamais renseignés ensemble. Public sur un cours publié, même après désinscription de l'auteur. |
| MiseAjour | `mises_a_jour` | `cours_id` → Cours | Créée automatiquement à chaque modification de contenu ; `cible_type` (`cours`, `module`, `lecon`), `cible_id`, `description`, `date`. |

Principes du modèle :

- Complétion d'un module/cours et note moyenne ne sont jamais stockées : elles se calculent.
- Les contraintes de la spécification (publication, exclusivité des rôles, appartenance des instructeurs) sont appliquées dans les services Laravel, dans une transaction.
- Adaptations MySQL : `Cours.tags` en `JSON` ; unicités partielles via des colonnes générées (`inscription_active`, `cle_organisation`) et index uniques.

## 4. Diagrammes

### 4.1 Cas d'utilisation

```text
                         ┌─────────────────────────────────────────────┐
                         │                 FormaFlow                   │
                         │                                             │
   Apprenant ───────────►│ Consulter le catalogue, filtrer, rechercher │
                         │ Voir la fiche d'un cours publié             │
                         │ S'inscrire / se connecter / gérer son compte│
                         │ S'inscrire à un cours, se désinscrire       │
                         │ Suivre ses leçons et sa progression         │
                         │ Commenter et noter après complétion         │
                         │                                             │
   Instructeur ─────────►│ Gérer ses cours, modules et leçons (08)     │
   indépendant           │ Publier / retirer, voir feedbacks (08)      │
                         │ Consulter ses statistiques agrégées (08/11) │
                         │                                             │
   Admin ───────────────►│ Gérer son organisation et instructeurs (09) │
   d'organisation        │ Affecter les instructeurs aux cours (09)    │
                         │ Consulter les statistiques agrégées (09/11) │
                         └─────────────────────────────────────────────┘
```

### 4.2 Classes (modèles Eloquent)

```text
Utilisateur 1 ── N Inscription 1 ── N ProgressionLecon N ── 1 Lecon N ── 1 Module N ── 1 Cours
Utilisateur 1 ── 1 Organisation 1 ── 1 Editeur 1 ── N Cours
Utilisateur 1 ── N ProfilInstructeur N ── N Cours   (via CoursInstructeur)
Inscription 1 ── N Commentaire   (cible : Cours, Module ou Lecon)
Cours 1 ── N MiseAjour
```

### 4.3 Séquence — scénario principal (découverte → inscription → lecture → note)

```text
Apprenant            Application Flutter           API Laravel + Sanctum           MySQL
   │                       │                              │                         │
   │ consulter catalogue   │ GET /api/v1/cours (public)   │                         │
   │──────────────────────►│─────────────────────────────►│ SELECT cours publiés    │
   │                       │◄─────────────────────────────│◄────────────────────────│
   │ ouvrir une fiche      │ GET /api/v1/cours/{cours}    │                         │
   │──────────────────────►│─────────────────────────────►│ fiche + modules actifs  │
   │ se connecter          │ POST /api/v1/auth/login      │                         │
   │──────────────────────►│─────────────────────────────►│ vérifie le mot de passe │
   │                       │◄── jeton Sanctum + profil ───│                         │
   │                       │ stocke le jeton (secure)     │                         │
   │ s'inscrire au cours   │ POST /cours/{id}/inscriptions│                         │
   │──────────────────────►│─────────────────────────────►│ crée l'inscription      │
   │ lire la leçon         │ GET /inscriptions/{id}/lecons/{lecon}                  │
   │──────────────────────►│─────────────────────────────►│ leçon + reprise         │
   │ marquer terminé       │ POST .../lecons/{lecon}/completer                      │
   │──────────────────────►│─────────────────────────────►│ progression recalculée  │
   │ noter (après fin)     │ PUT /inscriptions/{id}/note  │                         │
   │──────────────────────►│─────────────────────────────►│ note 1..5 + moyenne     │
```

## 5. Fonctionnement du système

### 5.1 Parcours apprenant (implémenté — 03 à 07)

1. **Catalogue public** : l'utilisateur ouvre l'application sur le catalogue des cours publiés. Il filtre par langue, niveau, tag ou durée, ou lance une recherche par mots-clés.
2. **Fiche cours** : il consulte le programme (modules et leçons actifs), les instructeurs (retirés inclus), la note moyenne, les commentaires publics et l'alerte de retrait programmé.
3. **Compte** : il s'inscrit ou se connecte (email + mot de passe). Le jeton Sanctum est conservé dans `flutter_secure_storage`. La déconnexion révoque le jeton côté API. Le profil permet de modifier le nom et l'objectif journalier de leçons (raccourcis 3 / 5 / 8).
4. **Inscription à un cours** : depuis la fiche d'un cours publié, il s'inscrit. Une seule inscription active est possible par utilisateur et cours. S'il se désinscrit, sa progression est supprimée ; une réinscription crée une inscription vierge.
5. **Mon apprentissage** : il retrouve tous ses cours inscrits (hors cours retirés) avec leur statut (`en_cours`, `termine`, `non_termine`), des filtres et un accès direct.
6. **Lecture et progression** : il lit la leçon, la marque terminée, et l'application le repositionne sur la première leçon active suivant la dernière leçon terminée par ordre `(Module.ordre, Lecon.ordre)`. La complétion module/cours est recalculée à la volée. L'objectif journalier est suivi.
7. **Feedback** : il publie des commentaires sur le cours, un module ou une leçon. Après complétion du cours, il attribue une note unique de 1 à 5, modifiable tant que son inscription est active.

### 5.2 Parcours instructeur indépendant (à faire — 08)

- Passage en instructeur indépendant exclusif avec le rôle d'admin d'organisation.
- Gestion de ses cours, modules et leçons : créer, modifier, publier, retirer.
- Publication conditionnée à au moins un instructeur renseigné.
- Consultation des feedbacks laissés sur ses cours et de statistiques **agrégées** sur ses cours publiés (inscriptions actives, taux de complétion, taux d'abandon, note moyenne, nombre de feedbacks, progression moyenne).
- Aucun accès à la progression individuelle d'un apprenant.

### 5.3 Parcours organisation (à faire — 09)

- Création d'une organisation avec un admin unique.
- Ajout d'instructeurs non-acteurs (profils sans compte) et d'un profil « organisation » utilisable comme instructeur.
- Affectation des instructeurs aux cours, retrait sans impact sur les cours.
- Statistiques **agrégées** par cours et par instructeur, sur les cours publiés.
- Aucun accès à la progression individuelle d'un apprenant.

### 5.4 Notifications in-app et cycle de vie (à faire — 10 et 11)

- Toute modification de contenu crée une `MiseAjour` dans la même transaction ; les notifications in-app en sont dérivées pour les inscriptions actives uniquement. L'utilisateur peut marquer « vu ».
- Un retrait programmé (cours, module ou leçon), temporaire ou permanent, fait l'objet d'une alerte préalable.
- À l'échéance : l'accès direct est bloqué par un dialogue et le cours disparaît de « Mon apprentissage ».
- Republication : la progression est restaurée pour un retrait temporaire ; une réinscription est obligatoire pour un retrait permanent.

### 5.5 Règles métier importantes

1. Seuls les cours au statut `publie` apparaissent dans le catalogue, la recherche, les filtres et « Mon apprentissage » ; une inscription directe à un cours non publié est refusée.
2. Une seule inscription active par `(utilisateur, cours)`. Se désinscrire clôture l'inscription avec `raison_desinscription = 'utilisateur'` et supprime sa progression dans une transaction.
3. La complétion d'un module ou d'un cours se calcule à partir des leçons actives terminées ; elle n'est jamais stockée.
4. La reprise se fait sur la première leçon active suivant la dernière leçon terminée par ordre `(Module.ordre, Lecon.ordre)` ; si aucune leçon active ne suit, repli sur la première leçon active non terminée ; `null` si tout est terminé.
5. Un cours passe à `publie` seulement s'il a au moins un `CoursInstructeur`.
6. Un commentaire cible soit le cours, soit un module, soit une leçon (jamais les deux). Les commentaires restent publics après désinscription de leur auteur.
7. Une note unique (1 à 5) par inscription est autorisée uniquement après complétion du cours ; la moyenne du cours est calculée dynamiquement.
8. La progression d'un apprenant n'est lisible que par lui ; instructeurs et organisations ne reçoivent que des statistiques agrégées.
9. Des contraintes s'appliquent dans une transaction : exclusivité des rôles, appartenance des instructeurs au même éditeur, publication avec instructeur, unicité admin/organisation.

## 6. Sécurité et gestion des rôles

### 6.1 Authentification et autorisation

- **Authentification** : email + mot de passe via Laravel Sanctum. L'API renvoie un jeton par appareil, joint en `Authorization: Bearer <token>`. La déconnexion révoque le jeton.
- **Stockage du jeton** : uniquement sur le téléphone via `flutter_secure_storage` (clé `auth_token`). Le jeton n'est jamais stocké dans la base côté application.
- **Rôle déduit** : pas de colonne rôle en base ; le rôle se calcule à partir des tables `Organisation` et `ProfilInstructeur` (voir 2.1).
- **Autorisations** : toute vérification de droits est faite par Laravel (Policies) avant écriture. Flutter peut masquer un bouton mais ne protège rien.
- **Séparation des rôles** : chaque cours appartient à un `Editeur` ; seul le propriétaire de cet éditeur peut modifier le cours et son contenu. Un cours brouillon ou retiré répond `404` à tout utilisateur qui n'en est pas propriétaire.
- **Erreurs** : `401` non connecté ou jeton invalide, `403` action interdite, `404` ressource introuvable, `422` données invalides. Côté Flutter, un `401` sur une route authentifiée efface le jeton et repasse l'utilisateur en déconnecté.

### 6.2 Données personnelles

- `mot_de_passe` haché (bcrypt via le cast Laravel) et `$hidden` : il n'est jamais renvoyé par l'API.
- Aucune donnée personnelle inutile exposée : les modèles Eloquent passent toujours par une API Resource.
- Pas de suppression physique : les inscriptions sont clôturées par `desinscrit_le`, les contenus retirés par `retire_le` et les statuts prévus par le modèle.
- La progression individuelle et l'identité de parcours ne sont jamais exposées aux instructeurs ni aux organisations, même à travers les statistiques (agrégées uniquement).
- Le jeton de connexion n'est lu et écrit que par `lib/core/`, jamais par un écran.

## 7. Aperçu de l'API

Préfixe commun : `/api/v1`. En-têtes : `Accept: application/json`, `Content-Type: application/json` (requêtes avec corps), `Authorization: Bearer <token>` pour les routes protégées.

Format des réponses :

- Succès : `{ "data": ... }` (objet, tableau ou `null`).
- Erreur : `{ "message": "...", "errors": { "champ": ["..."] } }`.

### Authentification et compte

| Méthode | Chemin | Auth | Description |
|---|---|---|---|
| `POST` | `/auth/register` | Non | Inscription (nom, email, mot de passe), retourne un jeton et le profil. |
| `POST` | `/auth/login` | Non | Connexion, retourne un jeton et le profil. |
| `POST` | `/auth/logout` | Oui | Révoque le jeton courant. |
| `GET` | `/auth/me` | Oui | Profil de l'utilisateur connecté et rôle déduit. |
| `PATCH` | `/auth/me` | Oui | Modifie le nom et/ou l'objectif journalier de leçons. |

### Catalogue et fiche cours (public)

| Méthode | Chemin | Description |
|---|---|---|
| `GET` | `/cours?q=&langue=&niveau=&tag=&duree_max=` | Liste des cours publiés, avec filtres et recherche. |
| `GET` | `/cours/{cours}` | Fiche complète : modules/leçons actifs, instructeurs (tous statuts), note moyenne, commentaires publics, alerte de retrait. `404` si brouillon ou retiré. |

### Inscription et Mon apprentissage

| Méthode | Chemin | Auth | Description |
|---|---|---|---|
| `GET` | `/inscriptions?statut=en_cours\|termine\|non_termine` | Oui | Inscriptions de l'utilisateur + objectif journalier (`objectif_jour`). |
| `POST` | `/cours/{cours}/inscriptions` | Oui | Crée une inscription active vierge. |
| `DELETE` | `/inscriptions/{inscription}` | Oui | Désinscription (soft delete + suppression de la progression). |

### Lecture et progression

| Méthode | Chemin | Auth | Description |
|---|---|---|---|
| `GET` | `/inscriptions/{inscription}/progression` | Oui | Résumé de progression cours/modules et leçon de reprise. |
| `GET` | `/inscriptions/{inscription}/lecons/{lecon}` | Oui | Leçon active, état terminé, progression, leçon suivante, objectif jour. |
| `POST` | `/inscriptions/{inscription}/lecons/{lecon}/completer` | Oui | Marque la leçon terminée (idempotent), renvoie l'état actualisé. |

### Commentaires et évaluations

| Méthode | Chemin | Auth | Description |
|---|---|---|---|
| `POST` | `/inscriptions/{inscription}/commentaires` | Oui | Crée un commentaire (cours, module ou leçon). |
| `PATCH` | `/commentaires/{commentaire}` | Oui | Modifie le texte d'un commentaire de l'utilisateur. |
| `PUT` | `/inscriptions/{inscription}/note` | Oui | Attribue ou modifie la note (1 à 5) après complétion du cours. |

Les routes des fonctionnalités 08 à 11 (espaces instructeur et organisation, notifications, cycle de vie et statistiques) seront définies dans leurs fiches respectives, encore à rédiger.

## 8. Interface utilisateur

### 8.1 Écrans mobile

| Écran | Fonctionnalité | Statut |
|---|---|---|
| Connexion et inscription (`AuthPage`) | 03 | Fait |
| Profil et compte (`ProfilPage`) | 03 | Fait |
| Catalogue des cours (`CataloguePage`) | 04 | Fait |
| Fiche cours (`CourseDetailPage`) | 04 | Fait |
| Mon apprentissage (`MonApprentissagePage`) | 05 | Fait |
| Lecteur de leçon (`LessonReaderPage`) | 06 | Fait |
| Dialogues de feedback (commentaire, note, désinscription) | 07 | Fait |
| Espace instructeur, édition de cours | 08 | À faire |
| Espace organisation | 09 | À faire |
| Notifications in-app | 10 | À faire |

L'onglet « Studio » ouvre pour l'instant une page temporaire « Écran à venir ». Les maquettes Stitch existent pour l'édition de cours, l'espace instructeur, l'espace organisation et les notifications.

### 8.2 Design system et navigation

- Base mobile 390 px, marges de page 20 px, barre de navigation flottante en pilule à 4 onglets : **Catalogue**, **Cours** (Mon apprentissage), **Studio**, **Profil**.
- Thème **FormaFlow** sombre d'abord (fond vert olive très foncé, accent vert citron électrique), avec thème clair aligné sur le réglage du téléphone. La profondeur vient des couches de couleur et de bordures d'1 px, pas des ombres.
- Polices : Instrument Sans (titres et libellés), Alata (texte courant), Source Code Pro (chiffres et compteurs).
- Composants partagés : boutons principal, secondaire et rond, carte de cours, puce de filtre, pastille de statut, barre de progression, carte d'avertissement, navigation flottante.
- Chaque écran gère ses trois états : chargement, erreur et contenu vide. Les textes de l'interface sont en français.

## 9. État d'avancement, limites et perspectives

### 9.1 État d'avancement (23 décembre 2026)

| Groupe | Fonctionnalités | État | Vérifications |
|---|---|---|---|
| A — Architecture et fondations | 01, 02 | Terminé et mergé dans `master` (PR #1) | `flutter analyze` sans erreur, 6 puis 21 tests |
| B — Parcours apprenant | 03, 04, 05, 06, 07 | Terminé et mergé dans `master` (PR #3) | `flutter analyze` sans erreur, `flutter test` 35/35 ; API `php artisan test` 13/13 (94 assertions) |
| C — Gestion des contenus | 08, 09 | À faire | Fiches encore vides |
| D — Services transversaux | 10, 11 | À faire | Fiches encore vides |

L'API Laravel + Sanctum et la base `elearning` (12 tables v2.3 + `personal_access_tokens`) sont dans le dépôt séparé `elearning_api`, migré sur MariaDB 10.11.16 en local. Un test manuel de bout en bout de l'application Flutter avec l'API reste à faire.

### 9.2 Limites du MVP

- Pas d'apprentissage hors ligne, pas de paiement ni d'abonnement, pas de notifications push (in-app uniquement).
- Pas de modération ni de signalement des commentaires, pas de suppression de compte, pas de transfert d'admin.
- Multi-admin d'organisation, multi-organisation par admin et cumul admin d'organisation + instructeur indépendant hors périmètre.
- Pas de stockage de fichiers : les leçons vidéo pointent vers une URL externe.
- Maquettes non encore branchées pour les fonctionnalités 08 à 11 (Studio = page temporaire).
- Points techniques différés : cours publié sans module, `retrait_prevu_le` dans le passé, changement de fuseau horaire, bornes d'objectif, réorganisation d'ordre, URL vidéo cassée, concurrence d'édition, perte réseau, pagination et rate limiting, email déjà utilisé, session expirée, CDN vidéo.

### 9.3 Perspectives

- Terminer les groupes C et D : espaces instructeur et organisation, notifications in-app, retrait programmé et statistiques agrégées.
- Faire le test manuel complet application Flutter ↔ `php artisan serve` et corriger les écarts éventuels.
- Ajouter la pagination et la limitation de débit, puis les notifications push.
- Couvrir les invariants restants par des tests Laravel et Flutter à chaque nouvelle fonctionnalité.

---

_Références : `elearning app context/project-overview.md`, `architecture-context.md`, `data-model.md`, `ui-context.md`, `code-standards.md`, `progress-tracker.md` et les fiches `features/01` à `07`. Ce document décrit l'état réel du dépôt au 23 décembre 2026 : les fonctionnalités 08 à 11 sont prévues mais pas encore implémentées._
