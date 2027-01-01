# Prompt 11 — Bilet Arayüzü

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı (2026-12-31). A, B ve C `main`'de (PR #27), gerçek telefonda denendi (§7.4) |
| Tarih | 2026-12-30 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 05, 06, 07, 09 |
| Referans dokümanlar | [`docs/design/bilet/`](../../design/bilet/index.html) (görsel kaynak), `docs/05-ui-ux-guidelines.md` (birincil), `docs/modules/challenges.md`, `docs/modules/checkins-review.md` §9, `docs/modules/leaderboard-penalties.md` §4, §8 |

## 1. Hedef

Uygulamanın görünümünü ve hareketlerini **Bilet** tasarımına geçirmek: her düello bir biniş kartıdır. Beş tasarım maketi (Vitrin, Bilet, Rota, Arena, Albüm) hazırlandı; kullanıcı 2026-12-30'da **Bilet'i seçti**. İstek: renkli, canlı, sıkıcı olmayan bir arayüz; animasyonlar da değişsin.

Aşamalar sırayla yapılır, her biri tek başına çalışır ve gösterilebilir durumdadır:

- **A. Temel ve ana sayfa:** tema, yazı tipi, alt çubuk, büyük bilet, bilet yığını, onay mührü
- **B. Düello:** kuponlu takvim, akış kartları, liderlik tablosu
- **C. Kanıt gönderme:** bilet biçimli form, koçanın yırtılması

**Kapsam dışı:** Yeni özellik, veri modeli, Security Rules ve Functions değişikliği. Giriş, ayarlar, bildirimler, sihirbaz, profil, arkadaşlar, hakem ve admin ekranlarının yerleşimi; bunlar yalnızca yeni temayı alır (D2). Diğer dört tasarım.

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. A aşaması: Temel ve ana sayfa](prompt/01-a-temel-ve-ana-sayfa.md)
   - [2. B aşaması: Düello](prompt/02-b-duello.md)
   - [3. C aşaması: Kanıt gönderme](prompt/03-c-kanit-gonderme.md)
   - [4. Kurallar](prompt/04-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-30 | İlk taslak: beş maketten Bilet seçildi. D1–D10 onay bekliyor |
| 2026-12-30 | D1–D10 önerildiği gibi onaylandı, A aşaması başladı |
| 2026-12-30 | A aşaması bitti; sonuçlar §7.1'de |
| 2026-12-30 | B aşaması bitti; sonuçlar §7.2'de |
| 2026-12-30 | C aşaması kodlandı; sonuçlar §7.3'te |
| 2026-12-31 | Gerçek telefonda denendi, tamamlandı; sonuçlar §7.4'te |
