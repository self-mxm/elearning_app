# 07 — Commentaires et évaluations

- **Groupe** : B — Parcours apprenant
- **Statut** : Implémentée sur la branche `feature/03-authentification-et-compte` (en attente de validation du branchement routeur et de revue)
- **Dépend de** : 04, 05, 06

## Objectif

Permettre à un apprenant inscrit de publier et modifier des commentaires (cours, module ou leçon) et d'attribuer une note unique (1 à 5) modifiable tant que son inscription est active, après complétion du cours.

## Contrat API (`/api/v1`, `auth:sanctum`)

| Méthode | Chemin | Corps | Succès | Détail `data` |
|---|---|---|---|---|
| `POST` | `/inscriptions/{inscription}/commentaires` | `{ "texte", "module_id"?: int\|null, "lecon_id"?: int\|null }` | `201` | Commentaire créé |
| `PATCH` | `/commentaires/{commentaire}` | `{ "texte" }` | `200` | Commentaire modifié (`modifie_le` UTC) |
| `PUT` | `/inscriptions/{inscription}/note` | `{ "note": 1..5 }` | `200` | `{ "note", "note_le", "note_moyenne_cours" }` |

- **Lecture publique** : incluse dans `GET /api/v1/cours/{cours}` (commentaires publics même après désinscription de leur auteur + note moyenne dérivée).
- **Erreurs** : `401` non connecté, `403` inscription/commentaire d'un autre utilisateur, `404` inscription clôturée / cours non publié / cible hors cours ou retirée, `422` `module_id` et `lecon_id` renseignés ensemble, texte vide, note hors `1..5`, ou **note avant complétion du cours**.

## Règles métier (issues des documents)

1. Un commentaire cible soit le cours (ni `module_id` ni `lecon_id`), soit un module, soit une leçon (jamais les deux).
2. Commentaires multiples autorisés par inscription ; publics sur un cours publié y compris après désinscription.
3. Note unique (`1..5`) par inscription, autorisée uniquement après complétion du cours, modifiable tant que l'inscription est active.
4. La note moyenne du cours est calculée dynamiquement (jamais stockée).

## Questions ouvertes / points différés

- Modération et signalement des commentaires : hors périmètre (`project-overview.md`).
