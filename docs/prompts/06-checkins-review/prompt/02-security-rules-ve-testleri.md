# Prompt 06.2 — Security Rules ve testleri

[Prompt 06](../README.md) · ← [Onaylanan kararları dokümanlara işle](01-onaylanan-kararlari-dokumanlara-isle.md) · [Functions: saf mantık](03-functions-saf-mantik.md) →

```text
2) Security Rules ve testleri
   - dailyCheckIns ve checkInReviews: istemci yazması tamamen kapanır. proofMedia: yalnızca
     penalty_proof kuralı kalır. Okuma kuralları değişmez. Kullanılmayan yardımcıları sil.
   - isModerator'ın yetki verdiği yazmalar (penalties, comments) moderatorAccepted da ister;
     okuma için atanan hakemin mevcut hakkı değişmez (BR-17).
   - storage.rules proofs: istemci hiçbir dosyayı silemez; okuma yalnızca get olur, list
     kapanır (modül §5). create değişmez. Silme ve listeleme için ret testi yaz.
   - rules-tests: yalnızca bu değişiklikler yüzünden anlamı değişen testleri güncelle, hangilerini
     neden değiştirdiğini §7'ye yaz. Kapanan her yol için oyuncu, hakem ve admin ile ret testi;
     modül §5'teki her istemci sorgusu için izin ve ret testi. Diğer testler değişmeden geçmeli.
   - reports kuralı checkin hedefini zaten kabul ediyor; yalnızca testini ekle.
   - firestore.indexes.json: modül §5'teki dört bileşik indeks.
```
