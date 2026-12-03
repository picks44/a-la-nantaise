---
name: stacks-scripts-sync
description: "Utiliser lorsque vous modifiez les stacks Supabase, les scripts locaux ou la sync Fixture Download."
paths:
  - "scripts/**"
  - "supabase-test/**"
  - "supabase/config.toml"
  - "supabase/schedule_fixture_sync.example.sql"
  - "supabase/functions/**"
  - "supabase/maintenance/**"
  - "supabase/functions/sync-fc-nantes/**"
---

## Critical rules

- Dev : `project_id` `a-la-nantaise`, API `127.0.0.1:54321`, Postgres `54322`, conteneur `supabase_db_a-la-nantaise`.
- Test : `a-la-nantaise-test`, API `55321`, Postgres `55322`, workdir `supabase-test/`. Pas de seed. Migrations = `supabase/migrations/`.
- Garde-fous : `scripts/supabase-dev-guards.mjs`, `scripts/supabase-test-shared.mjs`. Refuser `--linked`, une URL distante, la stack opposée et `CLI_INFLUENCING_ENV_VARS`.
- `npm run dev` : Vite seul.
- `npm run test:sql:local` : peut démarrer et reset la stack **test**.
- `npm run db:setup:realistic` : reset **dev** puis JSON figé `tests/fixtures/ligue-2-2026-fc-nantes.json`.
- `db:sync:fixtures:local` : resync locale. `--live` interroge le réseau, local seulement.
- `db:seed:predictions:local` : après le setup réaliste, par `external_id`, sans UUID de match en dur.
- Ne pas copier `supabase/.temp/` vers `supabase-test/`.

## Detail

Avant d’explorer le code sur ce périmètre, lisez `references/rule-body.md` en entier.

## Files in scope

Chemins du frontmatter `paths` et sections « Où intervenir » / équivalent dans `references/rule-body.md`.

## Related skills

- `postgres-rpc`
- `pwa-push`
- `tests-ci-vercel`
