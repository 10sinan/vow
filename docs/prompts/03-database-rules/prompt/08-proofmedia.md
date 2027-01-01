# Prompt 03.8 — proofMedia

[Prompt 03](../README.md) · ← [dailyCheckIns](07-dailycheckins.md) · [checkInReviews](09-checkinreviews.md) →

```text
8) proofMedia
   - read: üye, admin.
   - create: ownerId == uid, isPlayer, düello active, type == 'image', sizeBytes 1…5 MB,
     width/height > 0, source ve purpose enum. storagePath, docs/03 §4.3 yoluyla birebir aynı.
     purpose == 'penalty_proof' ise kendi pending cezası olmalı ve checkInId yerine
     penaltyId kullanılır.
   - update: yok. delete: sahibi; bağlı check-in yok ya da düzenlenebilir durumda (K3);
     ceza kanıtında ceza hâlâ pending.
```
