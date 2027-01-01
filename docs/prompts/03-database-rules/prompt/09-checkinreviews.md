# Prompt 03.9 — checkInReviews

[Prompt 03](../README.md) · ← [proofMedia](08-proofmedia.md) · [penalties, streaks, userBadges](10-penalties-streaks-userbadges.md) →

```text
9) checkInReviews (append-only)
   - read: üye, admin.
   - create: docs/06 §3.5 + K8. Düello active; reviewerId == uid; playerId ve challengeId
     check-in dokümanıyla aynı; playerId != uid; previousStatus gerçek durum; newStatus karara
     uygun; processed == false. reject ve appeal_reject için reason 10–500 karakter.
   - update, delete: yok (admin dahil).
```
