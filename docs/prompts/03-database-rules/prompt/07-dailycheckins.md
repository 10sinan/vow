# Prompt 03.7 — dailyCheckIns

[Prompt 03](../README.md) · ← [challengeInvites](06-challengeinvites.md) · [proofMedia](08-proofmedia.md) →

```text
7) dailyCheckIns
   - read: üye, admin. Kullanıcının kendi ID'siyle henüz olmayan bir check-in'i get etmesi
     reddedilmemeli ("bugün yükledim mi" kontrolü).
   - create: docs/06 §3.4 + K1. dayKey 8 haneli geçerli tarih; request.time, o günün
     UTC-12…UTC+14 aralığındaki olası sürelerinin içinde. mediaIds sayısı
     proofRequirements sınırlarında, tekrarsız. Her medya uid'e, bu düelloya ve bu check-in'e
     ait. noteRequired ise not zorunlu.
   - update, düzenleme: sahibi; status submitted/pending_review ve lastReviewId boş (K3);
     yalnızca note, mediaIds, updatedAt; create'teki doğrulamalar geçerli.
   - update, ek kanıt: sahibi; status needs_more_proof; yalnızca mediaIds, updatedAt; eski
     medyalar korunur, en az bir yeni medya eklenir, toplam ≤ 6 (K5); son kararın
     üzerinden 12 saat geçmemiş (FR-CI-07). Durumu Function değiştirir.
   - update, itiraz: sahibi; rejected→appealed, appealUsed henüz true değilken true yapılır,
     appealReason 10–500 (K4); son kararın (lastReviewId) üzerinden 24 saat geçmemiş.
   - Bütün istemci yazmaları düello active iken geçerlidir.
   - delete: sahibi, düzenleme ile aynı koşullar.
   - pointsAwarded, commentCount, reactions, reviewDeadline, lastReviewId istemciye kapalı.
```
