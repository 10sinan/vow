# Prompt 06.8 — Ekranlar

[Prompt 06](../README.md) · ← [Domain ve data](07-domain-ve-data.md) · [Testler](09-testler.md) →

```text
8) Ekranlar — modül §8.3, §9
   - S12, S13, S14, S15; Ana Sayfa bölümleri; düello ekranında Özet ve Akış sekmeleri (yalnızca
     active ve frozen); D4 onaylandıysa yeni hakem kartı ve seçimi. Rotalar modül §8.3'teki gibi; ek kanıt, istenen
     kanıtın ID'siyle açılır.
   - S13'te "Bildir": mevcut ReportRepository ve report_dialog, targetType checkin.
   - /check-ins/:id/review, hakem olmayanı veya kendi kanıtını açanı detaya yönlendirir.
   - Bugün, düellonun saat dilimindedir; gün veya pencere değişince ekran kendiliğinden yenilenir.
   - "Yalnızca kamera" düelloda galeri seçeneği hiç görünmez.
   - Karar düğmelerinden biri işlerken hepsi kapanır.
   - Bütün akışlar oturumdaki uid'e bağlıdır; çıkışta kapanır ve bellekteki fotoğraflar silinir.
   - Kategori adımı: yükleme hatası ile boş liste ayrılır. Boş listede "Henüz kategori yok"
     yazar. wizard_test.dart içindeki "categories: loading, error with retry, none" testinin
     "none" bölümü buna göre değişir.
   - Her ekran Loading / Error / Empty / Data. Metinler app_tr.arb + app_en.arb. %200 yazı
     boyutunda taşma olmamalı.
```
