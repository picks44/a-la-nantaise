# AGENTS.md

## 1. Périmètre et stack

- Pronostics privés sur les matchs du FC Nantes, pour un groupe fermé. SPA React. Pas de Supabase Auth (décision d’origine, commit `55669c2`, README).
- Les points, le reveal, les trophées et le verrouillage au coup d’envoi confirmé sont décidés dans Postgres. Le client affiche des états et envoie des RPC.
- Auth applicative : code de groupe, PIN, jeton opaque joueur, session admin distincte. Ne pas brancher `supabase.auth`.
- Le navigateur ne reçoit que la clé anon. L’accès direct aux tables est retiré (RLS sans policy, `REVOKE` dans `20260803100000_init.sql`).
- Calendrier officiel : Fixture Download. Ne pas réintroduire API-Football (retrait `20260804193000`, commit `f42e3cd`).
- UI en français. Ne pas committer ni afficher un secret.
- Le détail session côté client est dans la skill `frontend-react-session`. Le détail grants, `search_path` et asserts est dans la skill `postgres-rpc`.
- Vérifier `package.json`, `package-lock.json` et `.nvmrc` avant de citer une version. Repères : Node `>=22.12.0` (`.nvmrc` = `22`), npm `11.17.0`, React 19, Vite 8, TypeScript 6, Tailwind 4, React Router 7, `@supabase/supabase-js` 2, oxlint. `pnpm-lock.yaml` est ignoré.
- Routes dans `src/App.tsx` : `/`, `/calendrier`, `/classement`, `/parametres`, `/admin` (lazy, hors shell). Règles : `10` frontend, `20` SQL, `30` stacks et sync, `40` PWA/push, `50` qualité et déploiement.

## 2. Zones protégées et opérations distantes

- Ne jamais lire, afficher, éditer ni committer `.env`, `.env.local`, `.env.*.local`, dumps SQL ou secrets (clés service, VAPID privées, codes admin).
- Sans cible prouvée par l’utilisateur : pas d’`apply` de migrations distantes, deploy Edge, promotion Vercel, cron Vault distant ni `git push` / PR / merge / tag / release.
- Toute procédure qui publie exige un point GO unique avant la première action de publication ; sans GO : s’arrêter (`STOPPED — NO GO`).
- `db:setup:realistic` reset la stack dev ; `test:sql:local` peut reset la stack test : prudence sur données locales.
- Stack Supabase personnelle active : ne pas supposer l’état prod de `pg_cron`, Vault ou déploiements Vercel sans preuve de cette exécution.

## 3. Conventions

- Modifications minimales ; ne pas mélanger correctif de gate et évolution produit non demandée.
- Mapping SQL snake_case → camelCase et arguments `p_snake_case` dans `src/lib/api.ts` et `src/lib/adminApi.ts`.
- Client `src/lib/supabase.ts` avec `persistSession: false`.
- `verbatimModuleSyntax` ; oxlint `react/rules-of-hooks` en error.
- Tokens Tailwind 4 dans `src/index.css` ; pas de feuille CSS par composant.

## 4. Commandes qualité

- `npm run typecheck` (`tsc -b`) écrit des `tsbuildinfo` sous `node_modules/.tmp/` sans émettre de JS.
- `npm run lint` (oxlint) et `npm test` (`node --test` sur `tests/**/*.test.mjs`) ne modifient pas les sources attendues.
- `npm run build` écrit `dist/` et régénère le service worker PWA.
- `npm run test:sql:local` peut démarrer et reset la stack test : ce n’est pas une lecture seule.
- Scripts db : `db:setup:realistic`, `db:sync:fixtures:local` (`--live` = réseau local), `db:seed:predictions:local`.
- `npm run dev` : Vite seul. CI : `npm ci`, test, lint, build avec placeholders `VITE_*` (`.github/workflows/ci.yml`).
- Pas de suite E2E dans le dépôt. Les tests présents sont `node --test` et le SQL de la stack test.
- Aligner `tests/` si le contrat RPC change.

## 5. Politique strict/loose

- Ce n’est pas une interdiction. Une demande explicite peut le changer. Ne pas le changer au passage d’un correctif.
- Pas de cache serveur partagé (pas de React Query). Les pages chargent leurs bundles dans `src/lib/pageLoad.ts`.
- `AdminPage` regroupe joueurs, matchs et code d’accès dans un seul module.
- Session joueur dans `localStorage` (`aln_access_code`, `aln_session_token`). `aln_player_id` est effacée à la lecture : ne pas la reprendre comme identité.
- `strict` n’est pas activé dans `tsconfig.app.json`.
- Strict : nouvelles migrations, signatures RPC, asserts de session, grants `EXECUTE`, reveal et verrou SQL, précache PWA avec Supabase en `NetworkOnly`, CSP de `vercel.json`.
- Strict : ne pas recréer `recalculate_match_points(text, uuid)` ni exposer les helpers internes à `anon`.
- Loose : typo documentation, commentaires, ajustements oxlint sans changement de contrat, une fois les gates passées.

## 6. Documentation

- Doc opérationnelle : `README.md` seul. `docs/production-runbook.md` et `docs/rpc-round-foundation.md` ont été supprimés (`516c21a`).
- Sources vérifiables : `README.md`, `.env.example`, migrations et scripts du dépôt.
- Variables navigateur documentées : `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, `VITE_VAPID_PUBLIC_KEY` si push actif.
- `npm run env:frontend:effective` affiche le hostname effectif, pas les clés.
- Exemples cron (`schedule_fixture_sync.example.sql`, `schedule_push_reminders.example.sql`) : documentation, pas preuve d’activation prod.
- Ne pas inventer l’état distant (Supabase project ref, cron, déploiement Edge/Vercel) : signaler « non vérifié » ou demander confirmation.
- Mise à jour documentaire : skill `update-docs` sur demande explicite.

## 7. Reading skills

Before creating or modifying a file that matches a path listed in the Skills index, read the corresponding SKILL.md in full, before exploring the code. Do the same before answering a question about such a file when the answer depends on a domain rule. When several skills match, read all of them.

## 8. Skills index

| Skill | Usage | Chemins principaux |
| ----- | ----- | ------------------ |
| `frontend-react-session` | Parcours UI, session client, wrappers RPC | `src/pages/**`, `src/lib/api.ts`, `src/lib/adminApi.ts`, `src/context/**`, `src/index.css` |
| `postgres-rpc` | Migrations, asserts, grants, seed | `supabase/migrations/**`, `supabase/tests/**`, `supabase/seed.sql`, `supabase/seed-dev-predictions.sql` |
| `stacks-scripts-sync` | Stacks dev/test, scripts, sync fixtures, Edge sync | `scripts/**`, `supabase/functions/sync-fc-nantes/**`, `supabase-test/**`, `supabase/config.toml` |
| `pwa-push` | Shell PWA, Web Push, rappels | `vite.config.ts`, `src/lib/push.ts`, `src/components/PushNotificationsSection.tsx`, `supabase/functions/send-prediction-reminders/**` |
| `tests-ci-vercel` | Gates, CI, env, Vercel | `tests/**`, `.github/workflows/ci.yml`, `vercel.json`, `package.json`, `.oxlintrc.json` |
| _No domain skill_ | Transverse hors table | `README.md`, `supabase/config.toml` |

**Procédures** (run only on explicit request) : `mep`, `code-quality`, `update-docs`, `update-stack`, `update-agent-instructions`.

## 9. Instruction maintenance

- `AGENTS.md` et `.claude/skills/` sont la seule source d’instructions agent ; `CLAUDE.md` importe uniquement `@AGENTS.md`.
- Ne pas dupliquer les règles dans d’autres formats ni recréer des stubs d’instructions obsolètes.
- Proposer les réalignements via la procédure `update-agent-instructions` ; ne pas modifier les skills sans validation utilisateur.
- Contrôles de non-perte : `BASE_REF=<commit avant migration>` puis `bash .claude/skills/update-agent-instructions/scripts/non-loss.sh`.
- Vérification structure : `bash .claude/skills/update-agent-instructions/scripts/check-instructions.sh`.