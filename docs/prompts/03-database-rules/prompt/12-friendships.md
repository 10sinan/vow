# Prompt 03.12 — friendships

[Prompt 03](../README.md) · ← [comments](11-comments.md) · [notifications, reports](13-notifications-reports.md) →

```text
12) friendships
   - read: uid in userIds. Kendi uid'ini içeren, henüz olmayan ID get edilebilir.
   - create: requesterId == uid, addresseeId var olan başka bir kullanıcı, ID ve userIds
     alfabetik sıralı, status == 'pending'.
   - update: addressee pending→accepted/declined (respondedAt == request.time);
     iki taraf da engelleyebilir (blockedBy == uid); engeli yalnızca blockedBy değiştirir (K9).
   - delete: pending/accepted → iki taraf; declined → addressee (K7);
     blocked → blockedBy (K9).
```
