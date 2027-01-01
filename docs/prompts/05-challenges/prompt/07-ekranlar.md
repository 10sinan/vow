# Prompt 05.7 — Ekranlar

[Prompt 05](../README.md) · ← [Domain ve data](06-domain-ve-data.md) · [Oturum](08-oturum.md) →

```text
7) Ekranlar — modül §8.3, §9
   - AppShell: beş öğe, dört dal; (+) alt sayfa açar, seçili sekmeyi değiştirmez. Düellolar'da
     davet rozeti. Mevcut nav-* anahtarları korunur.
   - Sihirbaz: her adım kendi alanlarını doğrular; geri dönünce girilenler durur; değişiklik
     varken çıkış onay ister. Sunucu bir alanı reddederse o adıma dönülür.
   - Oyuncu-hakem seçeneğinin yanında 48 saat uyarısı (BR-10).
   - Düello özeti: başlama koşulları (startBlockers), iptal nedeni, "Şartlar değişti" bandı,
     §6.2'ye göre eylemler, kod ve paylaşma.
   - Önizleme ekranı kod ve davet için ortaktır; termsVersion'ı yanıtla birlikte gönderir.
   - Ana Sayfa düello bölümü ve S19'da ortak düellolar (yoksa bölüm gösterilmez).
   - Saatler düello saat diliminde, farklıysa yanında yerel karşılığıyla.
   - Her ekran Loading / Error / Empty / Data. Metinler app_tr.arb + app_en.arb. %200 yazı
     boyutunda taşma olmamalı.
```
