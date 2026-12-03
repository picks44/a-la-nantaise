---
name: tests-ci-vercel
description: "Utiliser lorsque vous modifiez les gates, la CI, le lockfile, TypeScript, les secrets ou Vercel."
paths:
  - ".env.example"
  - ".oxlintrc.json"
  - "package-lock.json"
  - "package.json"
  - "tsconfig.app.json"
  - "tsconfig.json"
  - "tsconfig.node.json"
  - "vercel.json"
  - ".github/**"
  - "tests/**"
  - ".github/workflows/ci.yml"
---

## Critical rules

- `npm run typecheck` (`tsc -b`) : pas de JS émis (`noEmit`), mais des `tsbuildinfo` dans `node_modules/.tmp/`.
- `npm run build` : ces `tsbuildinfo` plus `dist/`.
- `npm run lint` (`oxlint .`) et `npm test` (`node --test` sur `tests/**/*.test.mjs`) : pas de modification de source attendue. Pas de feed Fixture Download.
- `npm run test:sql:local` : reset possible de la base test. Hors CI.
- CI (`.github/workflows/ci.yml`) : `npm ci`, `npm test`, `npm run lint`, `npm run build`, placeholders `VITE_*`. Pas de secret, pas de deploy, pas de SQL Docker.
- `vercel.json` : fallback SPA et CSP. `connect-src` limité à `https://*.supabase.co` et `wss://*.supabase.co`. Vite local n’applique pas ces headers : ne pas élargir la CSP pour le développement.
- La CI ne déploie pas le frontend et n’applique pas les migrations, les Edge Functions, les secrets ni les cron.

## Detail

Avant d’explorer le code sur ce périmètre, lisez `references/rule-body.md` en entier.

## Files in scope

Chemins du frontmatter `paths` et sections « Où intervenir » / équivalent dans `references/rule-body.md`.

## Related skills

- `frontend-react-session`
- `postgres-rpc`
- `stacks-scripts-sync`
- `pwa-push`
