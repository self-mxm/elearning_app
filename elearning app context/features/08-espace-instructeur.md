# 08 — Espace instructeur (Flutter)

## Statut

**Validée le 24/12/2026 — périmètre réduit.**

Branche : `feature/08-espace-instructeur`, créée depuis `master`.

Cette fiche décrit le côté Flutter de la fonctionnalité 08. Elle s'appuie sur la spec API 08 déjà implémentée dans `elearning_api` et sur les maquettes `espace_instructeur/` et `dition_de_cours/`.

## Objectif

Donner à un instructeur indépendant un espace « Studio » dans l'application mobile pour :

- activer son profil d'instructeur indépendant s'il ne l'a pas encore ;
- consulter et modifier son profil public (nom, photo, bio) ;
- consulter ses statistiques agrégées ;
- créer, modifier et publier ses cours ;
- demander le retrait d'un cours.

L'espace Studio est réservé aux instructeurs indépendants. Un apprenant voit une proposition de devenir instructeur. Un administrateur d'organisation reçoit un message d'accès refusé (l'espace organisation relève de la fonctionnalité 09).

## Comportement attendu

### Accès à l'onglet Studio

- L'onglet Studio remplace la page temporaire actuelle.
- Au chargement, l'application lit `GET /api/v1/instructeur/profil` avec le jeton Sanctum.
- Si le profil existe : affichage du tableau de bord.
- Si l'utilisateur n'est pas connecté (`401`) : message invitant à se connecter, avec bouton vers `/connexion`.
- Si l'utilisateur n'a pas de profil instructeur (`404`) : écran d'activation avec un bouton « Devenir instructeur » qui appelle `POST /api/v1/instructeur/profil`.
- Si l'utilisateur est administrateur d'organisation (`403`) : message indiquant que l'espace instructeur indépendant n'est pas disponible pour ce compte.
- Après activation réussie : affichage du tableau de bord et actualisation de la session utilisateur.

### Tableau de bord instructeur

Inspiré de la maquette `espace_instructeur/screen.png` :

- en-tête « Studio » avec le nom de l'instructeur ;
- cartes de statistiques agrégées sur les cours publiés ;
- liste « Mes cours » : cours publiés et brouillons, avec statut, titre, description, et action « Gérer » ou « Éditer » ;
- bouton « Créer un cours » et bouton « Modifier le profil » ;
- état vide si aucun cours : message et bouton de création.

### Profil instructeur

- Consultation des champs publics : `nom`, `photo`, `bio`.
- Modification via `PATCH /api/v1/instructeur/profil` avec les seuls champs autorisés.
- Les champs inconnus ne sont pas envoyés.

### Cours

- Création via `POST /api/v1/instructeur/cours` : `titre` et `description` obligatoires ; `langue`, `niveau`, `duree_estimee_min`, `miniature`, `tags` facultatifs.
- Le cours créé est un brouillon.
- Modification via `PATCH /api/v1/instructeur/cours/{cours}` : seuls les champs de contenu et de présentation.
- Publication via `POST /api/v1/instructeur/cours/{cours}/publier`. En cas de prérequis manquant (`422`), afficher le message de l'API.
- Demande de retrait via `POST /api/v1/instructeur/cours/{cours}/retirer`, avec confirmation préalable. Afficher ensuite l'état « Retrait demandé ».
- Écran d'édition inspiré de `dition_de_cours/screen.png` : informations générales, actions d'enregistrement, de publication et de demande de retrait.

### Statistiques

- Source : `GET /api/v1/instructeur/statistiques`.
- L'API renvoie une liste d'indicateurs par cours publié : `cours_id`, `titre`, `inscriptions_actives`, `taux_completion_pourcent`, `taux_abandon_pourcent`, `progression_moyenne_pourcent`, `note_moyenne`, `nb_avis`, `nb_commentaires`.
- Les cartes globales sont calculées à partir des lignes : somme des inscriptions actives, moyenne pondérée de la complétion et de la progression par inscriptions actives, moyenne pondérée des notes par avis. L'abandon reste « — » car l'API renvoie `null`.
- Aucune donnée de progression individuelle n'est affichée.

## Périmètre inclus

- Modèles typés Flutter pour le profil instructeur, les cours et les statistiques.
- Repository, actions et providers Riverpod pour les routes API 08 utilisées.
- Écran Studio : activation, tableau de bord, profil, liste des cours.
- Formulaire de création et modification de cours.
- Publication et demande de retrait.
- Remplacement de la page temporaire de l'onglet Studio dans le routeur.
- Mise à jour de l'entrée « Devenir instructeur indépendant » du profil pour ouvrir Studio.
- Tests de conversion JSON, de repository/actions et des cas d'erreur.
- Mise à jour de `progress-tracker.md` et de cette fiche.

## Périmètre exclu

- Gestion des modules et leçons dans Flutter : aucune route `GET` API ne permet de les lire. À traiter après complément de l'API.
- Feedbacks récents : aucune route API 08 ne renvoie la liste des commentaires.
- Dates de retrait, choix temporaire/permanent et retrait de module ou de leçon : relève de la fonctionnalité 11.
- Espace organisation (fonctionnalité 09).
- Notifications in-app (fonctionnalité 10).
- Téléversement de fichiers ou de vidéos : seuls du texte ou une URL sont saisis.
- Modification du profil utilisateur classique (déjà en fonctionnalité 03).
- Statistiques par cours via une route dédiée : l'API 08 n'en fournit pas.

## Dépendances

- Fonctionnalité 02 : thème, composants partagés, client HTTP.
- Fonctionnalité 03 : authentification, jeton Sanctum, rôle `instructeur_independant`.
- Fonctionnalités 04 à 07 : affichage public des cours et des feedbacks.
- API 08 dans `elearning_api`, déjà dans `master`.
- API 11 pour le retrait programmé et permanent.
- Maquettes `espace_instructeur/` et `dition_de_cours/`.

## Fichiers et dossiers concernés

- `lib/features/instructeur/` : modèles, repository, providers, écrans, widgets.
- `lib/features/auth/screens/profil_page.dart` : entrée vers Studio.
- `lib/core/router/app_routes.dart` et `app_router.dart` : branchement de l'écran Studio et du formulaire de cours.
- `test/features/instructeur/` : tests de la fonctionnalité.
- `elearning app context/features/08-espace-instructeur.md` : cette fiche.
- `elearning app context/progress-tracker.md` : suivi.

## Fichiers protégés ou partagés

- Fichiers protégés non modifiés : `project-overview.md`, `stitch_plateforme_e_learning_mobile/`, `modele-donnees-elearning.canvas`, `pubspec.lock`, `.env`, migrations existantes.
- Fichiers partagés modifiés avec accord : `lib/core/router/app_routes.dart`, `lib/core/router/app_router.dart`, `lib/features/auth/screens/profil_page.dart`.
- Aucune nouvelle dépendance prévue.
- Aucune modification d'API ni de base de données prévue dans cette fiche.

## Règles métier

- Flutter n'applique aucune règle de sécurité : l'API vérifie le rôle et la propriété.
- Un cours créé est toujours `brouillon`.
- Un cours ne peut être publié que si l'API confirme les prérequis ; Flutter affiche le refus `422`.
- Toute modification est enregistrée par l'API dans une `MiseAjour` ; Flutter n'a pas à la créer.
- Un cours retiré n'est pas supprimé physiquement.
- Les statistiques sont uniquement agrégées et sans identité d'apprenant.

## États de chargement, d'erreur et de contenu vide

- Chargement : indicateur de progression sur le tableau de bord, la liste des cours et le formulaire.
- Erreur réseau : message avec bouton « Réessayer ».
- `401` : message de connexion requise avec bouton vers `/connexion`.
- `403` : message d'accès refusé (administrateur d'organisation).
- `404` sur le profil : écran d'activation « Devenir instructeur ».
- `404` sur un cours : message « Cours introuvable » et retour à la liste.
- `422` : erreurs affichées sous les champs concernés.
- Liste de cours vide : message et bouton « Créer un cours ».
- Statistiques vides ou aucun cours publié : cartes à zéro ou « — », sans erreur.

## Critères de validation

- L'onglet Studio ouvre l'espace instructeur à la place de la page temporaire.
- Un utilisateur non instructeur peut activer son profil depuis l'application.
- Un instructeur voit ses statistiques et ses cours.
- Un instructeur crée, modifie et publie un cours, et peut demander son retrait.
- Les erreurs `401`, `403`, `404`, `422` et réseau sont gérées.
- Aucune couleur ou taille codée en dur : le thème FormaFlow est utilisé.
- `flutter analyze` passe sans avertissement et `flutter test` passe.
- Aucun fichier protégé n'est modifié.

## Tests attendus

- Conversion JSON du profil, d'un cours et des statistiques.
- Calculs d'affichage des statistiques globales.
- Repository et actions : bonnes routes, bonnes méthodes HTTP, bons corps de requête.
- Providers : succès, erreur `404`/`403`/`401`, état vide.
- `flutter analyze` sans avertissement ; `flutter test` complet vert.

## Points reportés

- Lecture des modules et leçons : nécessite une route `GET` côté API.
- Écran complet d'édition des modules et leçons : après complément API.
- Feedbacks récents sur le tableau de bord : après complément API.
- Retrait programmé, date et retrait permanent : fonctionnalité 11.
- Tests API 08 absents dans `elearning_api/tests/Feature` : à prévoir séparément.
