# Prompt 03.15 — Testler

[Prompt 03](../README.md) · ← [storage.rules](14-storage-rules.md) · [Dokümantasyon](16-dokumantasyon.md) →

```text
15) Testler (rules-tests/)
   - test:emulator betiğini `--only firestore,storage` yap; test ortamına storage.rules'u ekle.
   - Ortak kurulum ve fixture'ları test/helpers/ altına al; testleri konu bazında dosyalara
     böl: reference-data, challenges, participants-invites, checkins-media, reviews,
     penalties, social, notifications-reports, storage. Jest test dosyalarını sırayla çalıştırmalı.
   - Her koleksiyonun her işlemi için en az bir izin ve bir ret testi; ret testlerinde
     misafir, üye olmayan, yanlış rol, yasaklı kullanıcı ve izinsiz alan senaryoları.
   - Ret testi doğru sebepten geçmeli: geçerli bir fixture'dan yalnızca TEK alanı boz.
   - docs/06 §6'daki her madde ve K3–K16'nın her biri için adı kararı belirten bir test.
   - Liste sorguları: düellolarım, liderlik tablosu, hakem kuyruğu, check-in akışı,
     check-in yorumları, arkadaşlarım, bildirimlerim, davetlerim. Üye olmayanın aynı
     sorgusu reddedilmeli.
   - "everything else (until Prompt 03)" bloğunu, tanımsız bir yolun admin dahil herkese
     kapalı olduğunu doğrulayan testle değiştir. Diğer auth testleri değişmeden geçmeli.
```
