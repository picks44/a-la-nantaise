# Update agent instructions

Entretien de `AGENTS.md` et `.claude/skills/`.

## Modes

- Défaut / `dry-run` : **lecture seule stricte**. Propositions dans la réponse. Pas d’écriture, pas de build, pas de `git fetch`, pas de fichier de brouillon.
- `apply` : **application** sur les écarts prouvés dans `AGENTS.md` et `.claude/skills/` seulement. Pas de réécriture stylistique globale.

Ne pas modifier le code applicatif. Ne pas commit. Ne pas réécrire la skill `mep` sauf chantier de publication demandé explicitement. Cette command n’est pas un préalable pour exécuter une opération demandée dans `/mep`.

## Fichiers attendus

`AGENTS.md` (contenu de l’ancienne règle `00`), skills de domaine `frontend-react-session`, `postgres-rpc`, `stacks-scripts-sync`, `pwa-push`, `tests-ci-vercel`, procédures `code-quality`, `update-stack`, `update-docs`, `update-agent-instructions`, `mep` ; `.cursor/` ne contient plus de rules ni de commands ; pas de `settings.json`, pas de `ignore.json`, pas de commande native.

## Contrôles

- Le contexte produit transverse est dans `AGENTS.md` uniquement.
- Globs comparés à l’arborescence : `src/index.css` dans `frontend-react-session` ; `PushNotificationsSection.tsx` et `schedule_push_reminders.example.sql` dans `pwa-push` ; `tsconfig*.json`, `.oxlintrc.json`, `package-lock.json` dans `tests-ci-vercel`.
- Les modes distinguent lecture seule stricte, validation avec sorties générées, et application. Aucun `dry-run` n’est décrit comme « zéro écriture » s’il autorise un build.
- Scripts : `test:sql:local` peut reset la stack test ; `db:setup:realistic` reset la dev ; `tsc -b` écrit des `tsbuildinfo` ; `vite build` écrit `dist/` ; `git fetch` écrit `.git`.
- Session client dans `frontend-react-session`, grants et `search_path` dans `postgres-rpc`. Pas de doublon long dans `AGENTS.md`.
- Versions lues dans `package.json` et `.nvmrc`.

## Apply

Corriger un fait périmé (script, route, glob, port). Ne pas transformer un état actuel en interdiction.

## Rapport

Écarts, fichiers proposés ou patchés, éléments laissés tels quels.