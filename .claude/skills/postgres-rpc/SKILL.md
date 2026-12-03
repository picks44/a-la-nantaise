---
name: postgres-rpc
description: "Utiliser lorsque vous modifiez les migrations Postgres, les asserts de session, le search_path ou les grants SQL."
paths:
  - "supabase/seed-dev-predictions.sql"
  - "supabase/seed.sql"
  - "supabase/migrations/**"
  - "supabase/migrations/*.sql"
  - "supabase/tests/**"
  - "supabase/tests/*.sql"
---

## Critical rules

- `verify_access_code(text)` : `assert_access_code`, retourne false si le code est refusé.
- `get_active_players(text)` : `assert_access_code`, puis la liste des joueurs actifs.
- `login_player(text, uuid, text)` : code de groupe, puis PIN via `crypt`.
- `login_admin(text)` : code admin via `crypt`, puis émission du jeton.
- `get_session_player(text)` résout le jeton elle-même, y compris `must_change_pin`.
- `logout_player(text)` et `logout_admin(text)` révoquent par hash de jeton et retournent false si le jeton est inutilisable.
- `change_player_pin(text, text, text)` vérifie le jeton et l’ancien PIN.
- `upsert_prediction(text, uuid, integer, integer)` : scores 0–15, horaire confirmé, statut ouvert, `now() < kickoff_at`.
- Reveal groupe : `get_match_group_reveal`, après session joueur. Le client ne duplique pas la condition SQL.
- Seed standard : codes et joueurs, zéro match, zéro prono. Ne pas modifier le bloc joueurs / PIN ni recopier ces identifiants.
- `SECURITY DEFINER` ne suffit pas. Fixer `search_path` (`public` ou `public, extensions`, comme les RPC actuelles). `CREATE OR REPLACE` sur la même signature conserve les ACL. Un `DROP FUNCTION` suivi d’une création rend `EXECUTE` à `PUBLIC` tant que le `REVOKE` n’est pas répété dans la même migration. Le client utilise la clé anon : un `GRANT EXECUTE` à `anon` est le modèle des RPC appelées par le navigateur.

## Detail

Avant d’explorer le code sur ce périmètre, lisez `references/rule-body.md` en entier.

## Files in scope

Chemins du frontmatter `paths` et sections « Où intervenir » / équivalent dans `references/rule-body.md`.

## Related skills

- `frontend-react-session`
- `stacks-scripts-sync`
- `tests-ci-vercel`
