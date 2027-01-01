# Prompt 07.2 — Functions: karar puanı yazar, ret kesinleşir

[Prompt 07](../README.md) · ← [Functions: saf hesap](01-functions-saf-hesap.md) · [Functions: gün kapanışı ve bitiş](03-functions-gun-kapanisi-ve-bitis.md) →

```text
2) Functions: karar puanı yazar, ret kesinleşir — BR-02, BR-07, BR-11, BR-18–20, BR-24
   - data/standingStore.ts: loadPlayer(tx, db, challengeId, uid) ilk yazmadan önce okur;
     settle(tx, db, player, change, now) yazar. Yalnızca değişen pointsAwarded yazılır. Düello
     dokümanı ve başka oyuncunun kaydı yazılmaz.
   - applyDecision, loadPlayer'ın sonucunu alır ve settle'ı çağırır. Bütün çağıranlar değişir;
     var olan testlerin karar ve hata beklentileri değişmez. checkIns.emulator.test.ts'teki
     runTick testi istisnadır: sonuca yeni listeler girer, dayKey'siz örnek kanıtlara dayKey eklenir.
   - scheduled/finalizeRejections.ts: rejected ve süresi geçmiş kanıtın süresini null yapar ve
     settle eder. Kanıt başına bir transaction; durum ve süre yeniden okunur; yalnızca active.
   - requireCanAppeal, süresi null olan redde deadline-passed verir. EXPIRES'a rejected EKLEME.
   - Ceza kaydı create ile, kanıtın ID'siyle yazılır.
   - users dokümanı yoksa genel seri yazılmaz.
```
