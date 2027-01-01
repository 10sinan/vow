# Prompt 07.4 — Functions ve kurallar: ceza işlemleri

[Prompt 07](../README.md) · ← [Functions: gün kapanışı ve bitiş](03-functions-gun-kapanisi-ve-bitis.md) · [Functions: hesap silme](05-functions-hesap-silme.md) →

```text
4) Functions ve kurallar: ceza işlemleri — BR-21–23, modül §6.3, §8.4, §11
   - domain/penalty.ts: penaltyActions, modül §6.3'ün tamamı. test/fixtures/penalty_actions.json
     örneklerini madde 6'da Dart da çalıştırır.
   - callable/penalties.ts: submitPenaltyProof ve resolvePenalty, checkInHandler düzeniyle.
     Yolu Function kurar; dosyanın varlığı, türü ve boyutu Storage'dan okunur; proofMedia
     create ile yazılır. Yinelenen istek modül §11'deki gibi zararsızdır.
   - Bitmiş düelloda affetme settle ÇAĞIRMAZ; yalnızca cezanın durumu değişir.
   - firestore.rules: penalties ve proofMedia istemciye tamamen kapanır, okuma değişmez.
     streaks okuması yalnızca scope == global olur. Kullanılmayan yardımcıları sil.
   - storage.rules penalties: okuma yalnızca get; silme kapanır; create değişmez.
   - rules-tests: yalnızca bu değişiklikler yüzünden anlamı değişen testleri güncelle, hangilerini
     neden değiştirdiğini §7'ye yaz. Kapanan her yol için oyuncu, hakem ve admin ile ret testi.
```
