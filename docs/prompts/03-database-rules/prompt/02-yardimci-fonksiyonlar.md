# Prompt 03.2 — Yardımcı fonksiyonlar

[Prompt 03](../README.md) · ← [Kararları dokümanlara işle](01-kararlari-dokumanlara-isle.md) · [Referans verisi](03-referans-verisi.md) →

```text
2) Yardımcı fonksiyonlar (firestore.rules)
   - challenge(cid), participant(cid), isMember(cid), isPlayer(cid), isModerator(cid),
     isChallengeOwner(cid). Mevcut isOwner(id)'yi yeniden tanımlama.
   - Ortak doğrulayıcılar: string uzunluğu, createdAt/updatedAt == request.time,
     snapshot karşılaştırması (K14).
   - Create'te keys().hasOnly + hasAll, update'te onlyChanges kullan.
   - Aşağıda aksi yazmadıkça her okuma ve yazma isActiveUser() ister (K2); admin dahil.
```
