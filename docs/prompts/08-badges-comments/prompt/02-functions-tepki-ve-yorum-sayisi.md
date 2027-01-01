# Prompt 08.2 — Functions: tepki ve yorum sayısı

[Prompt 08](../README.md) · ← [Kurallar ve indeks](01-kurallar-ve-indeks.md) · [Functions: rozetler](03-functions-rozetler.md) →

```text
2) Functions: tepki ve yorum sayısı — BR-07, BR-08, BR-10–12
   - domain/reaction.ts, callable/reactToCheckIn.ts (checkInHandler düzeniyle), triggers/
     onCommentWrite.ts. Hata kodları modül §11'de; yeni kod ekleme.
   - deleteCheckIn ve forgetCheckIns, kanıtı silerken görünür yorumlarını aynı transaction'da
     deleted yapar. Okumalar ilk yazmadan önce gelir.
   - Tepki ve sayı; revision, status, statusDeadline ve pointsAwarded alanlarına dokunmaz.
```
