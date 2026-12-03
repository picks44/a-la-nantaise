---
name: update-docs
description: "Rapproche le README et .env.example de l’implémentation"
argument-hint: "[audit]"
disable-model-invocation: true
---

Run this procedure only when the user explicitly asks for it.

# Update docs

Aligne la documentation versionnée sur le code. Ne réécrit pas le produit.

## Critical rules

- `audit` : **lecture seule stricte**. Aucun fichier écrit, pas de `tsc`, pas de `vite build`, pas de `git fetch`, pas de dossier de travail généré.
- Défaut : **application** limitée à `README.md` et `.env.example`.
- Ne pas modifier `src/`, `supabase/`, `scripts/` ni les tests. Ne pas commit.
- Hors périmètre sauf demande explicite : recréer `docs/`, ajouter un CHANGELOG, recopier les identifiants du seed.
- Arrêt : fait non vérifiable ici (projet Supabase distant, cron réellement actif, déploiement Vercel) : « point à confirmer », pas un fait.

## Contract

Read `references/workflow.md` for modes, sources, arrêt and rapport (texte d’origine intégral).

| Mode | Behavior |
| ---- | -------- |
| `audit` | Read-only |
| défaut | `README.md` and `.env.example` only |

## Inputs

Optional: `audit`.

## Workflow

Read `references/workflow.md` and apply per mode.

## Related skills

- `stacks-scripts-sync`, `tests-ci-vercel` for env, scripts and CI facts.