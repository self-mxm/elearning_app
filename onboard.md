# Onboarding du projet e-learning

Ce fichier décrit la procédure à suivre lorsqu’un collaborateur récupère le projet et démarre son agent.

Le collaborateur ne doit pas commencer par modifier le code. Il doit d’abord demander à son agent de lire ce fichier et de présenter l’état réel du projet.

## Commande de démarrage

Après avoir récupéré le dépôt, le collaborateur demande à son agent :

> Lis `onboard.md`, puis lis les fichiers de contexte présents dans `elearning app context/`. Présente-moi l’état actuel exact du projet, les fonctionnalités prévues, les groupes de fonctionnalités, les dépendances connues et les règles de développement que tu vas suivre. Ne modifie aucun fichier pour le moment.

## Présentation obligatoire de l’agent

L’agent doit présenter les éléments suivants avant toute modification.

### État actuel du dépôt

L’agent doit indiquer :

- que le projet est une application Flutter nommée `elearning_app` ;
- que le code applicatif actuel se trouve principalement dans `lib/main.dart` ;
- que le dossier `elearning app context/` contient les documents de référence ;
- que les maquettes du dossier `stitch_plateforme_e_learning_mobile/` servent de référence visuelle ;
- que `modele-donnees-elearning.canvas` et `data-model.md` décrivent le modèle de données ;
- que `progress-tracker.md` indique l’avancement connu ;
- que les onze fichiers du dossier `elearning app context/features/` sont actuellement vides ;
- qu’aucune fonctionnalité métier n’est considérée comme déjà développée tant qu’elle n’est pas indiquée comme terminée dans le suivi et vérifiée dans le code.

L’agent doit distinguer ce qui existe réellement dans les fichiers de ce qui est seulement prévu dans la documentation. Il ne doit pas présenter une maquette ou une spécification comme une fonctionnalité déjà implémentée.

### Fonctionnalités prévues

L’agent doit afficher la liste complète des fichiers présents dans `elearning app context/features/` :

1. `01-architecture-et-modele-de-donnees.md`
2. `02-socle-flutter-et-design-system.md`
3. `03-authentification-et-compte.md`
4. `04-catalogue-et-fiche-cours.md`
5. `05-inscription-et-mon-apprentissage.md`
6. `06-lecture-et-progression.md`
7. `07-commentaires-et-evaluations.md`
8. `08-espace-instructeur.md`
9. `09-espace-organisation.md`
10. `10-notifications-in-app.md`
11. `11-cycle-de-vie-et-statistiques.md`

Ces fichiers sont les emplacements des spécifications. Ils ne contiennent pas encore les détails de réalisation.

## Regroupement recommandé

Pour éviter que chacun travaille sur un sujet trop dispersé, les fonctionnalités sont regroupées en quatre domaines. Le propriétaire du dépôt attribue un groupe à chaque collaborateur.

### Groupe A — Architecture et fondations

Fichiers concernés :

- `01-architecture-et-modele-de-donnees.md`
- `02-socle-flutter-et-design-system.md`

Ce groupe définit la structure du projet, les règles communes, le thème, la navigation, les composants partagés, le client HTTP et les limites entre Flutter, l’API et la base de données.

Ce groupe doit être traité en premier ou suffisamment cadré avant les autres groupes, car les autres fonctionnalités en dépendent.

### Groupe B — Parcours apprenant

Fichiers concernés :

- `03-authentification-et-compte.md`
- `04-catalogue-et-fiche-cours.md`
- `05-inscription-et-mon-apprentissage.md`
- `06-lecture-et-progression.md`
- `07-commentaires-et-evaluations.md`

Ce groupe couvre le parcours de l’apprenant. L’ordre recommandé est l’authentification, puis le catalogue, puis l’inscription, ensuite la lecture et la progression, puis les commentaires et les évaluations.

### Groupe C — Gestion des contenus

Fichiers concernés :

- `08-espace-instructeur.md`
- `09-espace-organisation.md`

Ce groupe couvre la création, la modification, la publication et la gestion des cours par les instructeurs indépendants et les organisations.

Il dépend du socle, de l’authentification, du modèle de données et des règles de gestion des cours.

### Groupe D — Services transversaux

Fichiers concernés :

- `10-notifications-in-app.md`
- `11-cycle-de-vie-et-statistiques.md`

Ce groupe couvre les notifications, les mises à jour de contenu, les retraits temporaires ou permanents et les statistiques agrégées.

Il dépend de plusieurs autres fonctionnalités. Les règles doivent être spécifiées avant l’implémentation pour éviter les incohérences entre apprenants, instructeurs et organisations.

## Dépendances connues

L’agent doit signaler les dépendances suivantes :

```text
01 Architecture et modèle de données
        ↓
02 Socle Flutter et design system
        ↓
03 Authentification et compte
        ↓
04 Catalogue et fiche cours
        ↓
05 Inscription et Mon apprentissage
        ↓
06 Lecture et progression
        ↓
07 Commentaires et évaluations
        ↓
08 Espace instructeur
        ↓
09 Espace organisation
        ↓
10 Notifications in-app
        ↓
11 Cycle de vie et statistiques
```

Cet ordre est une base de travail. Si l’agent détecte une dépendance différente, il doit la présenter au collaborateur et l’inscrire comme question ouverte dans `progress-tracker.md`. Il ne doit pas inventer une solution silencieusement.

Les groupes peuvent être développés sur des branches séparées, mais une fonctionnalité ne doit pas utiliser un contrat encore indéfini dans une autre fonctionnalité. Dans ce cas, le collaborateur doit demander au propriétaire du dépôt de valider le contrat partagé avant de continuer.

## Choix du périmètre

Le propriétaire du dépôt attribue un groupe à chaque collaborateur. Le collaborateur choisit ensuite, avec son agent, la fonctionnalité de son groupe par laquelle il commence.

Le collaborateur transmet ensuite à son agent une demande de ce type :

> Le propriétaire du dépôt m’a attribué le groupe B — Parcours apprenant. Localise les fichiers de ce groupe, lis les documents de contexte nécessaires et explique-moi les dépendances avant de modifier quoi que ce soit.

L’agent doit confirmer :

- les fichiers de spécification concernés ;
- les documents de contexte à lire ;
- les dossiers de code qu’il pourra probablement toucher ;
- les fichiers partagés ou protégés ;
- les dépendances avec les autres fonctionnalités ;
- les points qui nécessitent une décision du propriétaire du dépôt.

Le collaborateur peut supprimer les fichiers de spécification qui ne concernent pas son travail uniquement sur sa branche locale et après confirmation explicite. La pratique recommandée est de les conserver, car ils servent de référence à toute l’équipe et leur suppression créerait du bruit dans la Pull Request.

## Règle de développement pour chaque fonctionnalité

Chaque fonctionnalité suit le même cycle. L’agent ne passe pas directement de la demande à l’implémentation.

### Étape 1 — Lire le contexte

L’agent lit au minimum :

- `project-overview.md` ;
- `architecture-context.md` ;
- `code-standards.md` ;
- `progress-tracker.md` ;
- `ui-context.md` si l’interface est concernée ;
- `data-model.md` si les données, modèles ou API sont concernés ;
- la fiche de la fonctionnalité concernée.

Pour une interface, il consulte également la maquette correspondante dans `stitch_plateforme_e_learning_mobile/`.

### Étape 2 — Rédiger la spécification

Le collaborateur peut demander à l’agent de rédiger la fiche à sa place ou la rédiger lui-même.

La fiche doit contenir :

- l’objectif de la fonctionnalité ;
- le comportement attendu ;
- le périmètre inclus ;
- le périmètre exclu ;
- les dépendances ;
- les fichiers ou dossiers concernés ;
- les fichiers protégés ou partagés ;
- les règles métier ;
- les états de chargement, d’erreur et de contenu vide ;
- les critères de validation ;
- les tests attendus ;
- les questions ouvertes.

L’agent présente ensuite la fiche au collaborateur. Il attend sa validation avant de considérer la spécification comme prête.

### Étape 3 — Mettre à jour le suivi

Après validation de la fiche, l’agent met à jour `progress-tracker.md` :

- la fonctionnalité passe à `In Progress` ou `En cours` ;
- le responsable et la branche sont indiqués ;
- le périmètre de la session est noté ;
- les dépendances et questions ouvertes sont ajoutées.

L’agent ne doit pas effacer les informations ajoutées par un autre collaborateur. Il modifie uniquement les lignes liées à son périmètre.

### Étape 4 — Implémenter

Après la validation de la spécification et la mise à jour du suivi, l’agent peut implémenter la fonctionnalité.

Il doit :

- rester dans le périmètre de la fiche ;
- ne pas inventer de comportement ;
- ne pas modifier les fichiers d’un autre périmètre ;
- ne pas ajouter de dépendance sans validation ;
- respecter l’architecture Flutter et les documents de contexte ;
- demander une décision si un contrat partagé manque.

Si plusieurs fonctionnalités sont attribuées à la même personne, l’agent les traite une par une. Il termine la première fiche avant de commencer la suivante.

### Étape 5 — Vérifier et mettre à jour

L’agent exécute les vérifications adaptées au code produit :

```powershell
flutter analyze
flutter test
```

Si une API Laravel est concernée, il exécute également les tests prévus dans le dépôt de l’API.

L’agent présente :

- les fichiers modifiés ;
- les tests exécutés ;
- les résultats ;
- les limites restantes ;
- les questions à transmettre au propriétaire du dépôt.

Il met ensuite `progress-tracker.md` à jour avec l’état réel de la fonctionnalité.

## Règles que l’agent doit toujours suivre

- Ne jamais commencer par coder sans avoir lu le contexte.
- Ne jamais considérer une maquette comme du code déjà implémenté.
- Ne jamais inventer une règle métier absente des documents.
- Ne jamais modifier l’architecture ou le modèle de données sans validation du propriétaire du dépôt.
- Ne jamais travailler sur plusieurs fonctionnalités indépendantes dans la même session.
- Ne jamais déclarer une fonctionnalité terminée sans vérification.
- Ne jamais écraser le suivi d’un autre collaborateur.
- Toujours signaler les dépendances et les questions ouvertes.
- Toujours attendre la validation du collaborateur après la rédaction de la spécification si l’agent l’a rédigée lui-même.

## Message que le collaborateur peut utiliser

```text
Lis onboard.md et présente-moi l’état actuel réel du projet sans modifier de fichier.
Présente ensuite les 11 fonctionnalités, leur regroupement, leurs dépendances et les règles de développement.
Le propriétaire du dépôt m’a attribué le groupe suivant : [indiquer le groupe].
Localise les fichiers de spécification de ce groupe et les documents de contexte nécessaires.
Propose la spécification de la première fonctionnalité, attends ma validation,
puis mets à jour progress-tracker.md avant de commencer l’implémentation.
```
