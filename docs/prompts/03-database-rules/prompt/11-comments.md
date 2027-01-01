# Prompt 03.11 — comments

[Prompt 03](../README.md) · ← [penalties, streaks, userBadges](10-penalties-streaks-userbadges.md) · [friendships](12-friendships.md) →

```text
11) comments
   - read: üye, admin.
   - create: üye veya admin; authorId == uid; text 1–300; status == 'visible'; checkInId var
     ve aynı düelloya ait.
   - update: yazar visible→deleted; hakem/admin visible→hidden ve hiddenBy == uid.
     Metin değişmez. delete: yok.
```
