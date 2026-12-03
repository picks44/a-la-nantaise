---
name: pwa-push
description: "Utiliser lorsque vous modifiez le shell PWA ou le Web Push."
paths:
  - "vite.config.ts"
  - "public/push-events.js"
  - "supabase/schedule_push_reminders.example.sql"
  - "src/components/PushNotificationsSection.tsx"
  - "src/components/PushReminderBanner.tsx"
  - "src/components/PwaInstallSection.tsx"
  - "src/components/PwaOfflineBanner.tsx"
  - "src/components/PwaUpdateBanner.tsx"
  - "src/hooks/useOnlineStatus.ts"
  - "src/hooks/usePushReminderBanner.ts"
  - "src/hooks/usePwaInstall.ts"
  - "src/hooks/usePwaUpdate.ts"
  - "src/lib/push.ts"
  - "src/lib/pushReminderBanner.ts"
  - "src/lib/pwa.ts"
  - "src/lib/vapid.ts"
  - "supabase/functions/_shared/pushReminderPlanner.ts"
  - "supabase/functions/_shared/pushServiceError.ts"
  - "supabase/functions/_shared/pushSmokeTest.ts"
  - "supabase/functions/_shared/webPush.ts"
  - "supabase/functions/send-prediction-reminders/**"
---

## Critical rules

- Precache du shell et des assets hashés. Supabase en `NetworkOnly` : hôte `*.supabase.co` et chemins `/rest|rpc|auth|functions|storage/v1/` (`vite.config.ts`).
- Pas de Background Sync, pas de CacheFirst sur les pronos, pas de file hors ligne.
- Cinq endpoints actifs par joueur ; réactiver un endpoint connu ne prend pas un slot.
- Le frontend ne reçoit que `VITE_VAPID_PUBLIC_KEY`.
- Ne pas l’appeler depuis l’UI joueur sans demande (`smoke_test`).
- Ne pas envoyer de push réel.

## Detail

Avant d’explorer le code sur ce périmètre, lisez `references/rule-body.md` en entier.

## Files in scope

Chemins du frontmatter `paths` et sections « Où intervenir » / équivalent dans `references/rule-body.md`.

## Related skills

- `stacks-scripts-sync`
- `postgres-rpc`
- `tests-ci-vercel`
