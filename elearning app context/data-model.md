# Data Model (v2.3)

Schéma de la base : **12 tables**. Ce fichier est la référence que l'agent consulte pour toute table, colonne, relation ou contrainte. Il reprend le canvas `modele-donnees-elearning.canvas`, qui en est la version visuelle.

Légende : `*` = optionnel · `PK` = clé primaire · `FK` = clé étrangère · `UQ` = unicité. Les colonnes `*_le` et `date` sont des horodatages, enregistrés en UTC.

## Vue d'ensemble

- **Acteurs** : `Utilisateur`, `Editeur`
- **Organisation et profils** : `Organisation`, `ProfilInstructeur`
- **Contenu** : `Cours`, `Module`, `Lecon`, `CoursInstructeur`, `MiseAjour`
- **Apprentissage** : `Inscription`, `ProgressionLecon`, `Commentaire`

Principes du modèle :

- Un cours appartient toujours à un **Editeur**, qui est soit un instructeur indépendant, soit une organisation.
- Les instructeurs d'une organisation sont des **non-acteurs** : des profils sans compte, affichés sur les cours.
- Le rôle d'un utilisateur n'est pas stocké : il se déduit des tables (voir `architecture.md`).
- La complétion et les moyennes ne sont jamais stockées : elles se calculent.

## Tables

### Utilisateur

Acteur : apprenant, instructeur indépendant ou admin d'organisation (les deux derniers sont exclusifs).

|Colonne|Notes|
|---|---|
|`id`|PK|
|`nom`||
|`email`|UNIQUE|
|`mot_de_passe`|haché|
|`objectif_quotidien_lecons*`|leçons par jour|
|`fuseau_horaire*`||
|`cree_le`||

### Editeur

Celui qui publie. Un éditeur par instructeur indépendant et un par organisation.

|Colonne|Notes|
|---|---|
|`id`|PK|
|`type`|`independant` \| `organisation`|
|`nom`||
|`cree_le`||

### Organisation

|Colonne|Notes|
|---|---|
|`id`|PK|
|`editeur_id`|FK → Editeur, UNIQUE|
|`admin_utilisateur_id`|FK → Utilisateur, UNIQUE|
|`description`||
|`cree_le`||

Admin unique, exclusif avec le rôle d'instructeur indépendant. Une organisation au maximum par admin.

### ProfilInstructeur

|Colonne|Notes|
|---|---|
|`id`|PK|
|`utilisateur_id*`|FK → Utilisateur|
|`editeur_id`|FK → Editeur|
|`type_profil`|`independant` \| `org_admin` \| `org_instructeur` \| `organisation`|
|`nom`||
|`photo*`||
|`bio*`||
|`cree_le`||
|`retire_le*`||

Contraintes :

- UQ `(utilisateur_id, editeur_id)` quand `utilisateur_id` n'est pas nul.
- UQ `(editeur_id)` quand `type_profil = 'organisation'`.
- `independant` et `org_admin` : `utilisateur_id` obligatoire.
- `org_instructeur` et `organisation` : `utilisateur_id` nul (non-acteur).

### Cours

|Colonne|Notes|
|---|---|
|`id`|PK|
|`editeur_id`|FK → Editeur|
|`titre`||
|`description`||
|`statut`|`brouillon` \| `publie` \| `retire`|
|`langue*`||
|`niveau*`||
|`duree_estimee_min*`||
|`miniature*`||
|`tags`|liste de textes|
|`cree_le`||
|`publie_le*`||
|`retrait_annonce_le*`||
|`retrait_prevu_le*`||
|`retire_le*`||
|`retrait_permanent`|booléen|

Publication : au moins un `CoursInstructeur` est obligatoire.

### CoursInstructeur

|Colonne|Notes|
|---|---|
|`cours_id`|FK → Cours|
|`instructeur_id`|FK → ProfilInstructeur|
|`role`|`createur` \| `instructeur`|

PK `(cours_id, instructeur_id)`. Le `ProfilInstructeur.editeur_id` doit être égal au `Cours.editeur_id`.

### Module

|Colonne|Notes|
|---|---|
|`id`|PK|
|`cours_id`|FK → Cours|
|`titre`||
|`ordre`||
|`cree_le`||
|`modifie_le*`||
|`retrait_annonce_le*`||
|`retrait_prevu_le*`||
|`retire_le*`||
|`retrait_permanent`|booléen|

UQ `(cours_id, ordre)`.

### Lecon

|Colonne|Notes|
|---|---|
|`id`|PK|
|`module_id`|FK → Module|
|`titre`||
|`contenu`|texte ou URL de vidéo|
|`type_contenu`|`video` \| `lecture`|
|`ordre`||
|`cree_le`||
|`modifie_le*`||
|`retrait_annonce_le*`||
|`retrait_prevu_le*`||
|`retire_le*`||
|`retrait_permanent`|booléen|

UQ `(module_id, ordre)`.

### Inscription

|Colonne|Notes|
|---|---|
|`id`|PK|
|`utilisateur_id`|FK → Utilisateur|
|`cours_id`|FK → Cours|
|`date`||
|`termine_le*`||
|`desinscrit_le*`||
|`maj_vues_le*`||
|`alertes_vues_le*`||
|`note*`|de 1 à 5|
|`note_le*`||
|`raison_desinscription*`|`utilisateur` \| `retrait_permanent`|

UQ partiel `(utilisateur_id, cours_id)` quand `desinscrit_le` est nul : une seule inscription active par utilisateur et par cours.

### ProgressionLecon

|Colonne|Notes|
|---|---|
|`inscription_id`|FK → Inscription|
|`lecon_id`|FK → Lecon|
|`terminee_le`||

PK `(inscription_id, lecon_id)`.

### Commentaire

|Colonne|Notes|
|---|---|
|`id`|PK|
|`inscription_id`|FK → Inscription|
|`module_id*`|FK → Module|
|`lecon_id*`|FK → Lecon|
|`texte`||
|`date`||
|`modifie_le*`||

CHECK : `module_id` et `lecon_id` ne sont pas renseignés en même temps (aucun des deux : le commentaire porte sur le cours). Les commentaires sont publics sur un cours publié, même après la désinscription de leur auteur.

### MiseAjour

|Colonne|Notes|
|---|---|
|`id`|PK|
|`cours_id`|FK → Cours|
|`type`||
|`cible_type*`|`cours` \| `module` \| `lecon`|
|`cible_id*`||
|`description`||
|`date`||

Créée automatiquement à toute modification de structure ou de contenu. Les notifications in-app en sont dérivées, pour les inscriptions actives uniquement.

## Relations

|De|Vers|Champ|Cardinalité|
|---|---|---|---|
|Utilisateur|ProfilInstructeur|`utilisateur_id*`|1-N|
|Utilisateur|Inscription|`utilisateur_id`|1-N|
|Utilisateur|Organisation|`admin_utilisateur_id`|1-1|
|Editeur|Organisation|`editeur_id`|1-1|
|Editeur|ProfilInstructeur|`editeur_id`|1-N|
|Editeur|Cours|`editeur_id`|1-N|
|ProfilInstructeur|CoursInstructeur|`instructeur_id`|1-N|
|Cours|CoursInstructeur|`cours_id`|1-N|
|Cours|MiseAjour|`cours_id`|1-N|
|Cours|Inscription|`cours_id`|1-N|
|Cours|Module|`cours_id`|1-N|
|Module|Lecon|`module_id`|1-N|
|Inscription|ProgressionLecon|`inscription_id`|1-N|
|Lecon|ProgressionLecon|`lecon_id`|1-N|
|Inscription|Commentaire|`inscription_id`|1-N|
|Module|Commentaire|`module_id*`|0-N|
|Lecon|Commentaire|`lecon_id*`|0-N|

## Contraintes applicatives

Appliquées dans les services Laravel, dans une transaction (voir `architecture.md`) :

- Exclusivité : un admin d'organisation ne peut pas avoir de `ProfilInstructeur` de type `independant`.
- `CoursInstructeur` : `instructeur.editeur_id` doit être égal à `Cours.editeur_id`.
- Un `ProfilInstructeur` de type `org_admin` a pour `utilisateur_id` l'`admin_utilisateur_id` de son organisation.
- Publication : `statut = 'publie'` exige au moins un `CoursInstructeur`.
- Un seul admin par organisation, une seule organisation par admin.

## Adaptations MySQL

Le modèle a été conçu pour PostgreSQL. Avec MySQL 8.0.16 ou plus :

- `Cours.tags` devient une colonne `JSON`.
- Les unicités partielles s'obtiennent avec une colonne générée et un index unique, car MySQL accepte plusieurs `NULL` dans un index unique :
    - `Inscription` : colonne `inscription_active` valant 1 si `desinscrit_le IS NULL`, sinon `NULL`, et index unique sur `(utilisateur_id, cours_id, inscription_active)`.
    - `ProfilInstructeur` (organisation) : colonne `cle_organisation` valant `editeur_id` si `type_profil = 'organisation'`, sinon `NULL`, et index unique sur cette colonne.
    - `ProfilInstructeur` `(utilisateur_id, editeur_id)` : un index unique simple suffit, les `utilisateur_id` nuls ne se bloquent pas entre eux.
- Les `CHECK` s'écrivent en SQL standard, par exemple `module_id IS NULL OR lecon_id IS NULL` pour `Commentaire`.

## Conventions Laravel

- Les colonnes de date suivent ce fichier (`cree_le`, `modifie_le`…) : les modèles Eloquent désactivent les horodatages automatiques (`$timestamps = false`) et gèrent ces colonnes eux-mêmes.
- Les noms de tables et de colonnes sont en snake_case, sans accents, comme dans ce fichier.
