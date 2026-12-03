---
name: update-agent-instructions
description: "Réaligne rules et commands sur le dépôt, en lecture seule par défaut"
argument-hint: "[dry-run] [apply]"
disable-model-invocation: true
---

Run this procedure only when the user explicitly asks for it.

# Update agent instructions

Entretien de `AGENTS.md` et `.claude/skills/` face au dépôt réel.

## Critical rules

- Défaut / `dry-run` : **lecture seule stricte**. Propositions dans la réponse. Pas d’écriture, pas de build, pas de `git fetch`, pas de fichier de brouillon.
- `apply` : **application** sur les écarts prouvés dans `AGENTS.md` et `.claude/skills/` seulement. Pas de réécriture stylistique globale.
- Ne pas modifier le code applicatif. Ne pas commit. Ne pas réécrire la skill `mep` sauf chantier de publication demandé explicitement. Cette procédure n’est pas un préalable pour exécuter une opération demandée dans `/mep`.
- Ne pas créer de stubs `.cursor/rules` ou `.cursor/commands`.
- Proposer les réalignements ; ne rien modifier sans validation utilisateur sauf mode `apply` explicitement demandé.

## Do not reintroduce

- `/update-cursor` et la commande `update-cursor.md` : renommées en cette skill, sans alias.
- `.cursor/rules/*.mdc` et `.cursor/commands/*.md` comme sources d’instructions : remplacées par `AGENTS.md` et `.claude/skills/` ; ne pas les recréer, même en stub.

## Contract

Read `references/audit-steps.md` for fichiers attendus, contrôles, apply and rapport (texte d’origine de `update-cursor`, chemins `.cursor/` décrits comme corpus historique à auditer, pas à recréer).

| Mode | Behavior |
| ---- | -------- |
| défaut / `dry-run` | Read-only audit |
| `apply` | Patch factual gaps in instructions only |

## Inputs

Optional: `dry-run` or `apply`.

## Workflow

1. Follow `references/audit-steps.md`.
2. Run `bash .claude/skills/update-agent-instructions/scripts/check-instructions.sh`.
3. Run `BASE_REF=<ref> bash .claude/skills/update-agent-instructions/scripts/non-loss.sh` when instructions moved or rewritten.
4. Report per `references/audit-steps.md` § Rapport.

## References

- `references/audit-steps.md` — procédure d’audit d’origine
- `scripts/check-instructions.sh`, `scripts/non-loss.sh`

## Related skills

- All domain skills in `AGENTS.md` § Skills index.