# Plateforme e-learning mobile

## Overview

Application mobile d'e-learning permettant à des apprenants de découvrir un catalogue structuré de cours, de s'y inscrire, de suivre leur progression leçon par leçon et de reprendre facilement là où ils s'étaient arrêtés. Elle permet aussi à des utilisateurs de devenir instructeurs indépendants pour créer, publier et gérer leurs propres cours, et à des organisations (écoles, universités, entreprises) de gérer un catalogue de cours enseignés par des instructeurs rattachés à l'organisation. Le problème résolu : offrir un accès mobile simple à un apprentissage structuré (cours → modules → leçons), avec un suivi de progression fiable et personnel, une gestion non brutale du retrait de contenu et un espace de gestion autonome pour les instructeurs indépendants et les organisations.

## Goals

1. Rendre 100 % des cours publiés accessibles via catalogue, filtres (langue, niveau, tags, durée) et recherche par mots-clés ; aucun cours brouillon ou retiré n'apparaît publiquement.
2. Garantir une progression fiable, personnelle et reprenable : reprise sur la première leçon active suivant la dernière leçon terminée par ordre, et recalcul exact de la complétion module/cours après ajout ou retrait de leçon.
3. Maîtriser le cycle de vie du contenu : `brouillon → publié → retiré` (temporaire ou permanent), retrait programmé notifié in-app, progression conservée et restaurée en cas de retrait temporaire, réinscription obligatoire en cas de retrait permanent.
4. Offrir aux instructeurs indépendants et aux organisations un espace autonome de gestion (cours, modules, leçons, instructeurs d'org) et de statistiques **agrégées** sur les cours publiés (inscriptions actives, taux de complétion, taux d'abandon, note moyenne, feedbacks, progression moyenne).
5. Permettre le feedback apprenant : commentaires multiples publics sur les cours publiés et note unique par inscription après complétion.

## Core User Flow

1. L'utilisateur ouvre l'app et parcourt le catalogue (cours publiés uniquement).
2. Il filtre ou recherche par mots-clés.
3. Il consulte la fiche d'un cours : programme, instructeurs (y compris retirés), note moyenne, commentaires publics, alerte de retrait éventuelle.
4. Il se connecte ou crée un compte, puis s'inscrit au cours.
5. Il accède à son espace **« Mon apprentissage »**, qui rassemble tous les cours auxquels il est inscrit (en cours, terminés, non terminés) et permet de filtrer pour n'afficher que ceux de son choix, et d'ouvrir facilement un cours.
6. Il suit la première leçon active et marque chaque leçon terminée.
7. À la réouverture, il est ramené à la première leçon active suivant la dernière leçon terminée par ordre.
8. À la fin du cours, il peut commenter et attribuer une note (1–5).
9. Il suit sa progression personnelle et son objectif journalier (leçons/jour), et reçoit les notifications in-app de mise à jour ou de retrait programmé.
10. Il peut se désinscrire à tout moment : **il perd alors sa progression** ; s'il se réinscrit plus tard, il repart de zéro comme une première inscription.

## Features

### Découverte & catalogue

- Catalogue des cours publiés uniquement.
- Filtres : langue, niveau, tags, durée.
- Recherche par mots-clés (titre, description, tags).
- Fiche cours : programme (modules/leçons actifs), instructeurs (tous, retirés inclus), note moyenne, commentaires publics, alerte de retrait programmé.

### Compte & inscription

- Inscription, connexion, déconnexion.
- Objectif journalier global (leçons/jour).
- Inscription à un cours (authentification requise, unicité active).
- Désinscription (soft delete, **progression perdue pour l'apprenant**) et réinscription (nouvelle inscription vierge).

### Mon apprentissage

- Espace personnel rassemblant tous les cours auxquels l'apprenant est inscrit.
- Statuts visibles : en cours, terminé, non terminé.
- Filtres pour n'afficher que les cours de son choix.
- Accès direct à un cours depuis cet espace.
- Les cours retirés (temporaire ou permanent) n'y figurent plus.

### Apprentissage & progression

- Leçons vidéo ou lecture, marquage terminé.
- Complétion module/cours dérivée des leçons actives terminées.
- Reprise selon l'ordre `(Module.ordre, Lecon.ordre)`.
- Suivi de l'objectif journalier.
- **Progression strictement personnelle** : aucun instructeur ni organisation n'a accès à la progression individuelle d'un apprenant.

### Feedbacks

- Commentaires multiples ciblant cours, module ou leçon.
- Commentaires publics sur cours publié, y compris après désinscription de leur auteur.
- Note unique par inscription après complétion, modifiable tant que l'inscription est active.
- Moyenne publique par cours.

### Notifications in-app & cycle de vie du contenu

- `MiseAjour` automatique sur toute modification structurelle ou de contenu.
- Notifications in-app limitées aux inscriptions actives, marquage « vu ».
- Retrait programmé (cours, module, leçon), temporaire ou permanent, avec alerte préalable.
- À échéance : accès direct bloqué par dialogue, disparition de « Mon apprentissage ».
- Republication : progression restaurée (temporaire) ou réinscription obligatoire (permanent).

### Espace instructeur indépendant

- Passage en instructeur indépendant (exclusif avec le rôle d'admin d'organisation).
- Gestion de ses cours, modules et leçons (créer, modifier, publier, retirer).
- Publication conditionnée à au moins un instructeur renseigné.
- **Statistiques agrégées uniquement** sur les cours publiés : inscriptions actives, taux de complétion, taux d'abandon, note moyenne, nombre de feedbacks, progression moyenne.
- Consultation des feedbacks (commentaires) laissés sur ses cours.
- **Aucun accès** à la progression individuelle d'un apprenant ni à son identité de parcours.

### Espace organisation

- Création d'organisation avec admin unique.
- Ajout d'instructeurs non-acteurs (profil sans compte).
- Profil « organisation » unique utilisable comme instructeur.
- Affectation des instructeurs aux cours, retrait sans impact sur les cours.
- **Statistiques agrégées** par cours et par instructeur, sur les cours publiés.
- **Aucun accès** à la progression individuelle d'un apprenant.

## Scope

### In Scope

- Modèle de données v2.3 (12 tables) et contraintes associées.
- Authentification utilisateur et gestion du compte courant.
- Catalogue, filtres, recherche, fiche cours.
- Inscription, désinscription, réinscription.
- **Espace « Mon apprentissage »** : liste des cours inscrits, statuts, filtres, accès direct.
- Progression personnelle, reprise, objectif journalier.
- Commentaires et notes.
- Notifications in-app dérivées et retrait programmé temporaire/permanent.
- Espace instructeur indépendant et espace organisation.
- Statistiques **agrégées** instructeur et organisation.

### Out of Scope

- Apprentissage hors ligne.
- Objectifs business (monétisation, abonnements, paiements).
- Notifications push (in-app uniquement au MVP).
- Modération et signalement des commentaires.
- Suppression de compte et transfert d'admin.
- Multi-admin d'organisation, multi-organisation par admin, cumul admin d'org + instructeur indépendant.
- Notifications aux utilisateurs non inscrits.
- Accès instructeur/org à la progression individuelle d'un apprenant (hors périmètre par conception).
- Onboarding/premier lancement dédié, centre de notifications détaillé, KPI apprenant formalisés et North Star.
- Points différés tracés : cours publié sans module, `retrait_prevu_le` dans le passé, changement de fuseau horaire, bornes d'objectif, réorganisation d'ordre, URL vidéo cassée, concurrence d'édition, perte réseau, pagination/rate limiting, email déjà utilisé, session expirée, CDN vidéo.

## Success Criteria

1. Un cours brouillon ou retiré n'apparaît jamais dans le catalogue, la recherche ou les filtres ; une inscription directe à un cours non publié est refusée.
2. Un utilisateur connecté peut s'inscrire à un cours publié ; une seule inscription active par `(utilisateur, cours)` ; la réinscription crée une nouvelle inscription vierge.
3. **« Mon apprentissage » affiche tous les cours inscrits de l'apprenant (en cours, terminés, non terminés), permet de les filtrer, et donne un accès direct à chacun ; un cours retiré n'y figure plus.**
4. La reprise positionne l'apprenant sur la première leçon active suivant la dernière leçon terminée par ordre ; la complétion module/cours est recalculée après ajout ou retrait de leçon.
5. Un retrait temporaire masque le cours de « Mon apprentissage » et bloque l'accès direct ; la republication restaure la progression. Un retrait permanent purge la progression et clôture les inscriptions avec raison `retrait_permanent`.
6. La publication d'un cours est refusée sans au moins un instructeur renseigné (l'organisation elle-même pouvant être instructeur).
7. Toute modification de contenu crée une `MiseAjour` et notifie uniquement les inscriptions actives ; le marquage « vu » met à jour `maj_vues_le`.
8. Un apprenant peut commenter un cours suivi (commentaires publics sur cours publié) et noter une seule fois après complétion (note modifiable tant que l'inscription est active).
9. **Sur désinscription, l'apprenant perd sa progression ; aucun instructeur ni organisation n'a accès à la progression individuelle d'un apprenant.**
10. Les dashboards instructeur et organisation affichent uniquement des statistiques **agrégées** sur les cours publiés : inscriptions actives (hors cours retirés), taux de complétion, taux d'abandon, note moyenne, feedbacks et progression moyenne.

_Référence : spec v2.3 — modèle 12 tables ; canvas Obsidian associé généré._