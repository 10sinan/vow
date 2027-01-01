# Prompt 03.4 — challenges

[Prompt 03](../README.md) · ← [Referans verisi](03-referans-verisi.md) · [challengeParticipants](05-challengeparticipants.md) →

```text
4) challenges
   - read: üye, sahip, atanmış hakem, admin (K11).
   - create: ownerId == uid, status == 'draft', moderatorAccepted == false,
     visibility == 'private'; sunucu alanları gönderilemez (K13).
   - Alan doğrulama: title 3–60, description ≤ 500, rules dolu ve ≤ 1000,
     maxParticipants 2–20, checkInWindow 0 ≤ start < end ≤ 1439, frequency
     (weekly ise timesPerWeek 1–7), proofRequirements 1 ≤ min ≤ max ≤ 3, penaltyRule
     (social/both ise socialText zorunlu), scoring docs/02 §6.1'deki sabit değerler (10/10/50),
     endDate > startDate ve süre en fazla 90 gün (yaz saati için 1 saat pay).
     categoryId var olan ve aktif bir kategori olmalı. Kesin 3–90 gün hesabı Prompt 05'te.
   - update (sahip): yalnızca draft/pending iken. ownerId, createdAt ve sunucu alanları
     değişmez. İzinli durum geçişleri: draft→pending, draft→cancelled, pending→cancelled.
     Sahip hiçbir zaman active, completed veya frozen yazamaz.
   - update (admin): yalnızca status + updatedAt. Geçişler: draft/pending/active→cancelled,
     active→frozen, frozen→active, frozen→cancelled.
   - delete: yok.
```
