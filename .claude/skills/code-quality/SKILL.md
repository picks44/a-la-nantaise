---
name: code-quality
description: "Diagnostic qualité et correctifs ciblés, sans évolution produit"
argument-hint: "[dry-run] [périmètre] [contraintes]"
disable-model-invocation: true
---

Run this procedure only when the user explicitly asks for it.

# Code quality

Renforce lint, types, tests et lisibilité. Pas de feature, pas de bump, pas de changement métier.

## Critical rules

- Ne pas commit, push, tag, déployer, ni modifier `package.json` / `package-lock.json`.
- `dry-run` : lecture seule puis validation avec sorties générées. Pas d’édition de source. Ce n’est pas « zéro écriture » : `tsbuildinfo` et, si le build est lancé, `dist/` sont produits. L’annoncer dans le rapport.
- Interdit, y compris en dry-run : `db:setup:realistic`, `db:sync:fixtures:local`, `db:seed:predictions:local`, `supabase db reset`, `supabase db push`, `git fetch`. Édition de `supabase/seed.sql`. Réintroduction d’API-Football, de Supabase Auth, de `recalculate_match_points(text, uuid)`. Affaiblir un test ou élargir la CSP pour faire passer un check.
- `npm run test:sql:local` n’est pas une validation locale anodine : il peut reset la base test. Uniquement en mode défaut, uniquement si le diff touche `supabase/migrations/`, `supabase/tests/` ou une signature RPC, et si Docker n’a pas été interdit. S’il n’est pas lancé, le dire. Ne pas le présenter comme vert.
- Application autorisée (défaut seulement) : fichiers du périmètre, plus un test existant cassé par ce correctif. Pas de nouvelle page, RPC, migration ou dépendance. Pas de React Query, de découpage d’`AdminPage` ou de Playwright ajoutés à cette occasion : ce sont des évolutions, pas des correctifs de gate.
- Arrêt : le correctif exigerait un changement de formule de points, de verrou SQL ou de contrat RPC non demandé. Un fichier hors périmètre est déjà modifié. L’environnement (Node, Docker) empêche une gate : le rapporter, ne pas contourner.

## Contract

Read `references/workflow.md` for niveaux d’effet, modes, entrées, application, interdit, procédure, arrêt and rapport (texte d’origine intégral).

| Mode | Behavior |
| ---- | -------- |
| défaut | Lecture seule, puis validation, puis application seulement pour un correctif sûr, puis validation à nouveau |
| `dry-run` | Lecture seule puis validation avec sorties générées ; pas d’édition de source |

## Inputs

Optional: `dry-run` ; périmètre (`src/`, `supabase/migrations/`, `tests/`, un fichier) ; contrainte (pas de Docker, pas de build).

## Workflow

Read `references/workflow.md` and execute its § Procédure steps in order.

## Related skills

- Domain skills for the scope: `frontend-react-session`, `postgres-rpc`, `stacks-scripts-sync`, `pwa-push`, `tests-ci-vercel`.