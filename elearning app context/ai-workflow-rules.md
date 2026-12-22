# AI Workflow Rules

## Approach

Construire ce projet par petites étapes, en suivant les spécifications. Les fichiers de contexte définissent ce qu'il faut construire (`project-overview.md`), comment (`architecture.md`, `code-standards.md`, `ui-context.md`) et où en est le travail (`progress-tracker.md`). Toujours implémenter à partir de ces fichiers : ne pas déduire ni inventer un comportement.

Chaque unité à construire est décrite par un fichier `.md` dans le dossier `features/`. L'agent lit celui de l'unité en cours et n'implémente que ce qu'il décrit.

Avant de commencer une étape, lire `project-overview.md`, `architecture.md`, `code-standards.md`, `progress-tracker.md` et le fichier de `features/` concerné.

**Dès que l'étape touche la base de données, un modèle ou une route de l'API**, lire aussi `data-model.md` : c'est la référence pour les tables, colonnes, relations et contraintes. Ne jamais inventer une colonne ni une table.

**Dès que l'étape touche l'interface** (écran, composant, thème, texte affiché), lire aussi `ui-context.md` et consulter le dossier de maquettes `stitch_plateforme_e_learning_mobile/` à la racine du projet : le design system `formaflow_design_system.md` et, pour chaque écran concerné, son dossier (`screen.png` et `code.html`). Ne construire aucun écran sans avoir regardé sa maquette.

L'API Laravel et l'application Flutter se construisent séparément : l'API d'abord, vérifiée par ses tests, puis l'écran qui l'utilise.

L'agent tient `progress-tracker.md` à jour lui-même, au fur et à mesure du travail.

## Scoping Rules

- Travailler sur une seule unité fonctionnelle à la fois (par exemple « inscription à un cours » ou « reprise de la progression »).
- Préférer de petits incréments vérifiables à de grands changements spéculatifs.
- Ne pas mélanger des frontières du système sans rapport dans une même étape.

## When to Split Work

Découper une étape si elle combine :

- Du code Laravel et du code Flutter : faire d'abord l'API et ses tests, puis l'écran.
- Un changement de structure de la base (migration) et une nouvelle fonctionnalité : faire la migration d'abord.
- Plusieurs rôles (apprenant, instructeur indépendant, organisation) : traiter un rôle à la fois.
- Le fonctionnement normal d'un contenu et son cycle de vie (brouillon, retrait programmé, retrait permanent) : traiter le fonctionnement normal d'abord.
- Plusieurs routes de l'API sans rapport entre elles.
- Un comportement qui n'est pas clairement défini dans les fichiers de contexte.

Si un changement ne peut pas être vérifié de bout en bout rapidement, il est trop large : le découper.

## Handling Missing Requirements

- Ne pas inventer de comportement produit absent des fichiers de contexte.
- Si une exigence est ambiguë, la clarifier dans le fichier de contexte concerné (ou dans le fichier de `features/`) avant d'implémenter.
- Si une maquette et un fichier de contexte se contredisent, ne pas trancher seul : noter la contradiction comme question ouverte dans `progress-tracker.md`.
- Si une exigence manque, l'ajouter comme question ouverte dans `progress-tracker.md` avant de continuer.
- Les points déjà listés comme « différés » dans `project-overview.md` (Out of Scope) ne sont pas implémentés.

## Protected Files

Ne pas modifier sans instruction explicite :

- `project-overview.md` : c'est la spécification de référence (v2.3). Les changements se font avec l'accord de l'auteur.
- `stitch_plateforme_e_learning_mobile/` : le dossier de maquettes est en lecture seule.
- `modele-donnees-elearning.canvas` : le canvas du modèle de données est en lecture seule. Si le schéma change, mettre à jour `data-model.md` et signaler que le canvas est en retard, sans le modifier.
- `vendor/`, `composer.lock`, `pubspec.lock` : ne jamais les éditer à la main.
- Les migrations déjà appliquées : en créer une nouvelle à la place.
- Les fichiers `.env` et tout fichier contenant des secrets.
- Les fichiers générés (`*.g.dart`, `*.freezed.dart`) : les régénérer, ne pas les modifier.

## Keeping Docs in Sync

Mettre à jour le fichier de contexte concerné chaque fois que l'implémentation change :

- L'architecture ou les frontières du système (`architecture.md`)
- Le schéma de la base : tables, colonnes, relations et contraintes (`data-model.md`)
- Le modèle de stockage en général (`architecture.md`)
- Les conventions ou standards de code (`code-standards.md`)
- L'apparence ou les composants (`ui-context.md`)
- Le périmètre des fonctionnalités (`project-overview.md`, avec l'accord de l'auteur)

## Before Moving to the Next Unit

1. L'unité fonctionne de bout en bout dans son périmètre défini.
2. Aucun invariant défini dans `architecture.md` n'est violé.
3. `progress-tracker.md` reflète le travail terminé.
4. `php artisan test` passe pour ce qui touche l'API.
5. `flutter analyze` passe sans avertissement, et `flutter test` pour ce qui touche l'app.
