# Prompt 02.7 — Cloud Functions

[Prompt 02](../README.md) · ← [Router](06-router.md) · [Security Rules](08-security-rules.md) →

```text
7) Cloud Functions — functions/src
   - domain/username.ts: isValidUsername() (BR-03), normalize (trim + lowercase).
   - triggers/onUserCreate.ts: firebase-functions/v1 auth.user().onCreate → users/{uid}
     ve users/{uid}/private/data, BR-05 varsayılanlarıyla. Idempotent olsun (doküman
     varsa üzerine yazma).
   - triggers/onUserDelete.ts: users/{uid}, private/data, usernames/{username} silinir.
     Diğer koleksiyonlar için `// TODO(prompt-NN)` notu bırak.
   - callable/completeProfile.ts: v2 onCall, region europe-west1.
     - request.auth yoksa → unauthenticated.
     - email_verified false ise → failed-precondition.
     - Kullanıcı adı geçersizse → invalid-argument.
     - Transaction: usernames/{name} varsa → already-exists; users/{uid}.username zaten
       doluysa → failed-precondition. Aksi halde ikisini yaz.
     - displayName 1–40 karakter, timezone geçerli bir IANA adı olmalı.
   - index.ts'te hepsini export et.
```
