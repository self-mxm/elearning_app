# 04 — Catalogue et fiche cours

- **Groupe** : B — Parcours apprenant
- **Statut** : Implémentée sur la branche `feature/03-authentification-et-compte` (en attente de validation du branchement routeur et de revue)
- **Dépend de** : 01, 02, 03
- **Prérequis pour** : 05, 06, 07

## Objectif

Exposer le catalogue public des cours publiés (recherche, filtres) et la fiche détaillée d'un cours publié (programme actif, instructeurs actifs et retirés, note moyenne dérivée, commentaires publics, alerte de retrait programmé).

## Contrat API (`/api/v1`, public)

| Méthode | Chemin | Paramètres / Corps | Succès | Détail `data` |
|---|---|---|---|---|
| `GET` | `/cours` | `?q=&langue=&niveau=&tag=&duree_max=` | `200` | Liste de résumés de cours (`publie` uniquement) |
| `GET` | `/cours/{cours}` | — | `200` | Fiche complète (`modules` et `lecons` actifs, `instructeurs` tous statuts inclus, `note_moyenne`, `nb_avis`, `commentaires`, `retrait_prevu_le`, `retrait_permanent`) |

- **Erreurs** : un cours `brouillon` ou `retire` répond `404` à tout utilisateur non propriétaire (`code-standards.md`).

## Règles métier (issues des documents)

1. Aucun cours `brouillon` ou `retire` n'apparaît dans le catalogue, la recherche ou les filtres.
2. Filtres : `langue`, `niveau`, `tags`, durée max (`duree_estimee_min`), recherche par mots-clés (`titre`, `description`, `tags`).
3. La fiche cours affiche les modules et leçons **actifs** (`retire_le IS NULL`), **tous** les instructeurs (retirés inclus), la note moyenne dérivée et les commentaires publics (même après désinscription de leur auteur).
4. Aucune route ne renvoie de progression individuelle.

## Questions ouvertes / points différés

- Pagination / rate limiting : différés dans `project-overview.md`.
- Bouton « Enregistrer ce cours » (bookmark) présent dans la maquette `fiche_cours` : absent des specs et du modèle de données (non implémenté).
- Branchement dans `lib/core/router/app_router.dart` / `app_routes.dart` : à valider avant modification des fichiers partagés.
