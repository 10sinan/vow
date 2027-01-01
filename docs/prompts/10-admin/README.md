# Prompt 10 — Admin Paneli ve Moderasyon

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı (2026-12-30) |
| Tarih | 2026-12-29 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 03, 04, 06, 07, 08, 09 |
| Referans dokümanlar | `docs/modules/admin.md` (birincil), `docs/modules/auth.md`, `docs/modules/challenges.md`, `docs/modules/checkins-review.md`, `docs/modules/leaderboard-penalties.md`, `docs/modules/badges-comments.md`, `docs/modules/notifications.md`, `docs/02-functional-requirements.md` §10, `docs/04-database-design.md` §3, `docs/05-ui-ux-guidelines.md` §3–7, `docs/06-authentication-authorization.md` |

## 1. Hedef

Admin panelini Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Admin yetkisi verme ve alma, ilk admini oluşturan betik
- Rapor kuyruğu: içerik kaldırma, uyarma, askıya alma, yasaklama
- Askının kendiliğinden bitmesi, yasaklının düellolardan çıkması, `/blocked` ekranında neden
- Kategori ve rozet ekleme, düzenleme, kapatma

**Kapsam dışı:**
- Düello dondurma ve iptal, adminin düello ekranı ve ceza affetme düğmeleri, dondurma bildirimleri, dondurulan günlerin telafisi (Prompt 10b, D1)
- İkinci retten sonra admin'e başvuru (D3), rozet görseli yükleme (D9), `roles` düzenleme, push (Prompt 09b)

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. Kurallar ve indeksler](prompt/01-kurallar-ve-indeksler.md)
   - [2. Functions: yetki](prompt/02-functions-yetki.md)
   - [3. Functions: moderate](prompt/03-functions-moderate.md)
   - [4. Functions: askı bitişi, yasak, hesap silme](prompt/04-functions-aski-bitisi-yasak-hesap-silme.md)
   - [5. Functions: bildirimler](prompt/05-functions-bildirimler.md)
   - [6. Domain ve data](prompt/06-domain-ve-data.md)
   - [7. Ekranlar: yetki, raporlar, kullanıcılar, /blocked](prompt/07-ekranlar-yetki-raporlar-kullanicilar-blocked.md)
   - [8. Ekranlar: kategoriler ve rozetler](prompt/08-ekranlar-kategoriler-ve-rozetler.md)
   - [9. Testler](prompt/09-testler.md)
   - [10. Dokümantasyon](prompt/10-dokumantasyon.md)
   - [11. Kurallar](prompt/11-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-29 | İlk taslak: modül dokümanıyla birlikte yazıldı. D1–D16 onay bekliyor |
| 2026-12-29 | D1–D16 önerildiği gibi onaylandı ve §2.4'teki dokümanlara işlendi |
| 2026-12-29 | Çalıştırıldı: kod ve otomatik testler tamam, manuel akış bekliyor |
| 2026-12-30 | Uygulama tarafı incelendi, beş küçük hata düzeltildi; akış Android emülatöründe denendi |
| 2026-12-30 | Telefondaki manuel akış tamamlandı |
