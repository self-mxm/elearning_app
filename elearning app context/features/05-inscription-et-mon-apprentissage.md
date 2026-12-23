# 05 — Inscription et Mon apprentissage

- **Groupe** : B — Parcours apprenant
- **Statut** : Implémentée sur la branche `feature/03-authentification-et-compte` (en attente de validation du branchement routeur et de revue)
- **Dépend de** : 03, 04
- **Prérequis pour** : 06, 07

## Objectif

Permettre à un apprenant authentifié de s'inscrire à un cours publié, de se désinscrire (perte de sa progression), de se réinscrire (inscription vierge), et de consulter son espace « Mon apprentissage » avec statuts et filtres.

## Contrat API (`/api/v1`, `auth:sanctum`)

| Méthode | Chemin | Paramètres / Corps | Succès | Détail `data` |
|---|---|---|---|---|
| `GET` | `/inscriptions` | `?statut=en_cours\|termine\|non_termine` | `200` | `{ "objectif_jour": { "lecons_aujourd_hui", "objectif" }, "inscriptions": [...] }` |
| `POST` | `/cours/{cours}/inscriptions` | — | `201` | Inscription active créée (vierge) |
| `DELETE` | `/inscriptions/{inscription}` | — | `200` | `null` (désinscription soft delete + suppression `progression_lecons`) |

- **Erreurs** : `401` non connecté, `403` inscription d'un autre utilisateur, `404` cours inexistant ou non publié / inscription introuvable ou déjà clôturée, `422` déjà inscrit activement.

## Règles métier (issues des documents)

1. Inscription uniquement sur un cours `publie`.
2. Une seule inscription active (`desinscrit_le IS NULL`) par `(utilisateur, cours)`.
3. Désinscription : `desinscrit_le = now UTC`, `raison_desinscription = 'utilisateur'`, suppression de toutes les lignes `progression_lecons` de l'inscription (dans une transaction).
4. Réinscription ultérieure : nouvelle ligne `inscriptions` vierge.
5. « Mon apprentissage » exclut les cours retirés (`statut != 'publie'`).
6. Statuts dérivés : `termine` (100 % des leçons actives terminées), `en_cours` (au moins 1 et < total), `non_termine` (0 leçon terminée).

## Questions ouvertes / points différés

- Changement de fuseau horaire pour l'objectif journalier : différé dans `project-overview.md` (calcul effectué en UTC).
- Branchement dans `lib/core/router/app_router.dart` / `app_routes.dart` : à valider avant modification des fichiers partagés.
