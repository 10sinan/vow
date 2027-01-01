# Prompt 07.3 — Functions: gün kapanışı ve bitiş

[Prompt 07](../README.md) · ← [Functions: karar puanı yazar, ret kesinleşir](02-functions-karar-puani-yazar-ret-kesinlesir.md) · [Functions ve kurallar: ceza işlemleri](04-functions-ve-kurallar-ceza-islemleri.md) →

```text
3) Functions: gün kapanışı ve bitiş — BR-08–17
   - scheduled/closeDays.ts: oyuncu başına bir transaction. missed kaydı modül §5'teki bütün
     alanları taşır. Düellodaki closedThrough, bütün aktif oyuncular bitince yazılır.
   - scheduled/completeChallenges.ts: BR-12'nin bütün koşulları ve BR-17'nin bütün yazmaları tek
     transaction'da. Yeni indeks: challenges, status ASC, endDate ASC.
   - runTick adımları sırayla çalıştırır: başlat, süresi dolanlar, kesinleşen retler, gün
     kapanışı, bitiş. Bir adımın veya tek bir kaydın hatası diğerlerini durdurmaz, sonunda
     bildirilir. Sayfalama, hatalı kayıtta takılmamalı.
   - onChallengeStatusChange: active → completed geçişinde bekleyen hakem daveti expired olur.
   - D13 onaylandıysa: leaveChallenge, active düelloda endDate'ten sonra challenge-not-open verir;
     Dart'ta allowedActions ayrılmayı göstermez. modules/challenges BR-16 ve §6.2 ile docs/06
     dipnot 5'i güncelle.
   - lastCheckInDayKey'i COUNTERS'tan ve rules-tests/test/helpers/world.ts'ten kaldır;
     perfectBonus: 0 ve closedThrough: null ekle.
```
