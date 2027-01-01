# Prompt 03.13 — notifications, reports

[Prompt 03](../README.md) · ← [friendships](12-friendships.md) · [storage.rules](14-storage-rules.md) →

```text
13) notifications, reports
   - notifications: alıcı okur, yalnızca isRead (bool) + updatedAt günceller, siler.
     create: yok.
   - reports: admin okur. create: reporterId == uid, targetType enum, reason 1–500,
     status == 'open'. update: admin; status→resolved/dismissed, resolvedBy == uid, action.
     delete: yok.
```
