---
name: update-stack
description: "Audit des dépendances npm et plan par lots, sans application par défaut"
argument-hint: "[dry-run] [apply <lot>]"
disable-model-invocation: true
---

Run this procedure only when the user explicitly asks for it.

# Update stack

Dépendances npm de ce dépôt unique, par lots.

## Critical rules

- Défaut / `dry-run` : **lecture seule stricte du dépôt**. Inventaire et plan. Interdit : modifier `package.json` ou `package-lock.json`, `npm install`, `npm update`, `npm audit fix`.
- `apply` : **application** du lot nommément accepté, puis validation avec sorties générées.
- Ne pas lancer `npm update` global ni `npm audit fix --force`.
- Ne pas commit. Ne pas déployer.
- Node `>=22.12.0`, `.nvmrc` = `22`, `packageManager` npm `11.17.0`. Pas de pnpm ni yarn. TypeScript 6 : ne pas passer à 7 sans accord. La CLI Supabase `2.111.0` est une exigence du README, hors `package.json`.
- Apply : un lot à la fois, versions explicites. Puis `npm run typecheck`, `npm run lint`, `npm test`, `npm run build` (ces commandes écrivent `tsbuildinfo` et `dist/`). Si `vite-plugin-pwa` bouge : Supabase doit rester `NetworkOnly`. Échec : ne pas enchaîner le lot suivant.

## Contract

Read `references/workflow.md` for modes, runtime, lots, apply and rapport (texte d’origine intégral).

| Mode | Behavior |
| ---- | -------- |
| défaut / `dry-run` | Audit + plan only |
| `apply` | Named lot only, then gates |

## Inputs

Optional: `dry-run` or `apply` with an explicitly named lot.

## Workflow

Read `references/workflow.md` and follow its § Lots and § Apply when applicable.

## Related skills

- `pwa-push` when `vite-plugin-pwa` changes.
- `tests-ci-vercel` for gates and CI alignment.