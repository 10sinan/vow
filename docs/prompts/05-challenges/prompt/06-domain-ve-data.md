# Prompt 05.6 — Domain ve data

[Prompt 05](../README.md) · ← [Betikler](05-betikler.md) · [Ekranlar](07-ekranlar.md) →

```text
6) Domain ve data (Dart) — modül §8.1, §8.2
   - Paketler: timezone (bütün bölgeleri içeren veri seti) ve share_plus. Başka paket ekleme.
   - Domain saf Dart. UI hangi eylemi göstereceğini yalnızca allowedActions'tan öğrenir.
   - Taslak: düello ID'si sihirbaz açılınca bir kez üretilir. Yazma ve iptal onlineWrite ile;
     ilk kayıtta okunan doküman users/{uid}'dir (ReportRepositoryImpl gibi). Tekrar deneme modül
     §11'deki üç duruma göre işler.
     Yazılan alan kümesi firestore.rules'taki hasFields ile birebir aynı olmalı.
   - Failure.challenge(ChallengeErrorCode) ve callable'lar için ortak hata çevirici;
     completeProfile'ın davranışı değişmemeli. Hata, varsa alan veya kişi bilgisini de taşır (§11).
```
