# Prompt 07.1 — Functions: saf hesap

[Prompt 07](../README.md) · ← [Görev ve okunacaklar](00-gorev.md) · [Functions: karar puanı yazar, ret kesinleşir](02-functions-karar-puani-yazar-ret-kesinlesir.md) →

```text
1) Functions: saf hesap (functions/src/domain, birim testli) — BR-01–09, BR-14, BR-15, BR-24
   - scoring.ts: isFinalRejection(checkIn); standingOf(rules, checkIns, penalties, closedThrough).
     Sonuç; score, currentStreak, longestStreak, approvedCount, rejectedCount, missedCount,
     penaltyCount ve gün başına puandır. score bitiş bonusunu içermez. rules, ilk sayılan günü
     de taşır; kısaltılmış haftalık hedef onaylanan D15'e göre uygulanır (BR-05, BR-09).
   - closing.ts: lastClosedDay(challenge, now); missedDays(challenge, closedThrough, through,
     checkIns). Gün bitiminden sonraki pay 5 dakikadır.
   - globalStreak.ts: addApprovedDay(streak, dayKey). result.ts: resultOf(players, perfectBonus).
   - En az şu örnekler test edilir (günlük, ceza puansız): onay onay onay = 36; onay kaçırma
     onay = 17 ve seri 1; onay açık onay = 23 ve seri 2; açık olan kesin reddedilirse 17 ve
     seri 1; 12. ardışık onay 20 puan. Haftada 3: üç onay = 31. Haftada 2: üç onay = 21.
     Haftada 6, ilk haftada 5 gün sayılıyor: beş onay = 51 ve seri 1 (D15).
   - test/fixtures/rankings.json: sıralama örnekleri; madde 6'da Dart da çalıştırır.
```
