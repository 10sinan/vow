# Prompt 11.4 — Kurallar

[Prompt 11](../README.md) · ← [C aşaması: Kanıt gönderme](03-c-kanit-gonderme.md)

```text
HER AŞAMADA
- Loading / Error / Empty / Data durumlarının dördü de yeni görünümdedir.
- Azaltılmış harekette her şey doğrudan son hâlindedir. Hareket süresince dokunma engellenmez,
  açılış hareketi sekme değişiminde ve her yenilemede tekrar oynamaz.
- 320 dp genişlik, %200 yazı, TR ve EN, açık ve koyu temada taşma yok; bunun için widget testi yaz.
- Durum renk + ikon + metin; dokunma alanı en az 48 dp; ekran okuyucu metinleri korunur.
- Metinler ARB'den gelir (TR ve EN), aralıklar AppSpacing'den.
- §2.6 dışındaki bir testin beklentisi değişmek zorunda kalırsa dur ve sor.

SON OLARAK
- docs/05 ve modül dokümanları, bu dosyanın §7'si ve Durum alanı, docs/prompts/README.md.

KURALLAR
- docs/ veya onaylı kararlarla çelişen yeni bir durum çıkarsa uygulamadan önce bana sor.
- Her adımdan sonra kod derlenmeli. Ayrı branch'te çalış, sonunda draft PR aç; merge etme.
- Sonunda Doğrulama Adımları'nı çalıştır ve çıktıları raporla. Doğrulayamadığın bir şeyi
  "tamamlandı" diye raporlama.
```
