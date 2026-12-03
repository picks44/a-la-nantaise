---
name: mep
description: "Préparation release par voies, sans publication par défaut"
argument-hint: "[refresh] [dry-run] [opération nommée]"
disable-model-invocation: true
---

Run this procedure only when the user explicitly asks for it.

# MEP

## Critical rules

- Ce dépôt n’a pas de procédure de release versionnée (version `0.0.0`, pas de tag, pas de `CHANGELOG`, pas de workflow de deploy). Le mode par défaut ne publie rien et ne comble pas ce vide.
- Phase 0 obligatoire : exécuter `scripts/mep-scope.sh` et appliquer son résultat avant tout `git push`, déploiement (Vercel, Edge, migrations distantes, cron) ou autre publication.
- Un seul **GO** explicite de l’utilisateur avant la première action de publication (`git push`, déploiement, promotion, apply distant). Sans GO : s’arrêter avec `STOPPED — NO GO` ; reprise avec `bash .claude/skills/mep/scripts/mep-scope.sh --resume`.
- `dry-run` : préparation selon `references/preparation-command.md`, puis s’arrête au point GO sans publier.
- Le déroulé modes, voies, procédure par défaut, opération nommée, arrêt et rapport est **uniquement** dans `references/preparation-command.md` (texte intégral, inchangé).

## Contract

Lisez et suivez `references/preparation-command.md` pour tout hors Phase 0 et hors point GO.

| Invocation | Comportement |
| ---------- | ------------ |
| `/mep` | Phase 0, puis `preparation-command.md`, point GO, puis publication seulement après GO |
| `/mep dry-run` | Phase 0, puis préparation ; arrêt au GO |
| `/mep refresh` | `git fetch` autorisé (voir `preparation-command.md` § Modes), puis Phase 0 et préparation |
| `/mep` après `STOPPED — NO GO` | `bash .claude/skills/mep/scripts/mep-scope.sh --resume`, puis reprendre |

## Inputs

Facultatif : `refresh`, `dry-run`, ou une opération nommée avec cible prouvée.

## Workflow

### Phase 0 — `mep-scope.sh`

```bash
bash .claude/skills/mep/scripts/mep-scope.sh
# après STOPPED — NO GO : bash .claude/skills/mep/scripts/mep-scope.sh --resume
# branche équivalente confirmée : --source <branche>
```

Le script est lecture seule. Appliquer **uniquement** le code de sortie et `outcome_hint` / `outcome_reason` :

| Sortie | Décision |
| ------ | -------- |
| exit `0`, `outcome_hint=CONTINUE` | Poursuivre avec `references/preparation-command.md` |
| exit `10`, `outcome_hint=NO-OP` | Rapporter NO-OP (`published_version`, scope vide) et **arrêter** |
| exit `20`, `outcome_hint=BLOCKED` | Rapporter `outcome_reason` et **arrêter** |
| `outcome_reason=wrong_branch:*` | Bloquer sauf `--source` confirmé par l’utilisateur |
| `outcome_reason=preexisting_dirty` | Bloquer ; sans `--resume`, tout fichier sale bloque ; avec `--resume`, seuls `.work/mep/*` sont tolérés |
| `outcome_reason=source_behind_remote` / `source_diverged` | Bloquer |
| `outcome_reason=missing_ref:*` / `git_error:*` / `usage:*` | Bloquer |

Clés utiles au rapport (informatives) : `current_branch`, `head`, `working_tree`, `source_sync_state`, `ahead`, `behind`, `total_release_scope`, `release_diff_files`, `published_version`.

### Déroulé

Après Phase 0 `CONTINUE`, exécuter **dans l’ordre** les sections de `references/preparation-command.md` (Modes, Voies, Procédure par défaut, Opération nommée, Arrêt, Rapport).

### Point GO

Avant la première publication (`git push`, déploiement, apply distant, etc.) : présenter la préparation et attendre un GO explicite. Refus ou absence : `STOPPED — NO GO`. `dry-run` s’arrête ici.

## References

- `scripts/mep-scope.sh`
- `references/preparation-command.md`

## Related skills

- `code-quality`, `update-docs`, `update-stack`, `update-agent-instructions`
- `stacks-scripts-sync`, `tests-ci-vercel`