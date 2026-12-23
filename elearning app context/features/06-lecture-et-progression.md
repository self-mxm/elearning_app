# 06 — Lecture et progression

- **Groupe** : B — Parcours apprenant
- **Statut** : Implémentée sur la branche `feature/03-authentification-et-compte` (en attente de validation du branchement routeur et de revue)
- **Dépend de** : 05
- **Prérequis pour** : 07

## Objectif

Permettre à l'apprenant inscrit de lire une leçon active, de la marquer comme terminée, de suivre sa complétion module/cours recalculée à la volée, et de reprendre sur la première leçon active suivant la dernière leçon terminée par ordre `(Module.ordre, Lecon.ordre)`.

## Contrat API (`/api/v1`, `auth:sanctum`)

| Méthode | Chemin | Corps | Succès | Détail `data` |
|---|---|---|---|---|
| `GET` | `/inscriptions/{inscription}/progression` | — | `200` | Résumé progression cours/modules + `lecon_reprise` |
| `GET` | `/inscriptions/{inscription}/lecons/{lecon}` | — | `200` | Leçon active, état `terminee`, progression cours/module, `lecon_suivante`, objectif jour |
| `POST` | `/inscriptions/{inscription}/lecons/{lecon}/completer` | — | `200` | Même structure actualisée (idempotent) |

- **Erreurs** : `401` non connecté, `403` inscription appartenant à un autre utilisateur (progression strictement personnelle), `404` inscription clôturée, cours non publié, module ou leçon retirés / hors cours.

## Règles métier (issues des documents)

1. Complétion module/cours dérivée des leçons actives terminées, jamais stockée (`architecture-context.md`).
2. Reprise : première leçon active suivant la dernière leçon terminée par ordre `(Module.ordre, Lecon.ordre)` ; si aucune leçon active ne suit mais des leçons actives antérieures restent non terminées, repli sur la première non terminée ; `null` si tout est terminé.
3. `Inscription.termine_le` est mis à jour en UTC lorsque toutes les leçons actives sont terminées (et effacé si de nouvelles leçons actives non terminées existent).
4. Aucun instructeur ni organisation n'accède à la progression individuelle d'un apprenant.

## Questions ouvertes / points différés

- URL vidéo cassée / lecteur vidéo natif / CDN : différés dans `project-overview.md` (`contenu` affiché comme texte ou lien vidéo).
- Cours publié sans module/leçon : différé dans `project-overview.md` (`0` leçons actives → complétion `0%`, `lecon_reprise = null`).
