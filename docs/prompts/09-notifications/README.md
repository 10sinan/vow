# Prompt 09 — Uygulama İçi Bildirimler

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı (2026-12-29) |
| Tarih | 2026-12-28 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 04, 05, 06, 07, 08 |
| Referans dokümanlar | `docs/modules/notifications.md` (birincil), `docs/modules/profile-friends.md`, `docs/modules/challenges.md`, `docs/modules/checkins-review.md`, `docs/modules/leaderboard-penalties.md`, `docs/modules/badges-comments.md`, `docs/02-functional-requirements.md` §9, `docs/04-database-design.md` §3.15, §6, `docs/05-ui-ux-guidelines.md` §3–7 |

## 1. Hedef

Uygulama içi bildirimleri Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Dört sekmede zil ikonu ve okunmamış sayısı
- Bildirim listesi, okundu işaretleme, ilgili ekrana geçiş
- Arkadaşlık, davet, düello, inceleme, karar, ceza, yorum ve rozet bildirimlerinin otomatik üretilmesi
- Geçersiz kalan bildirimin kaybolması; hesap silinince temizlik

**Kapsam dışı:**
- Push, bildirim izni, FCM token'ları, günlük hatırlatma, ayarlardaki anahtarların etkisi (Prompt 09b)
- Dondurma ve rapor bildirimleri (Prompt 10)

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. İndeks, TTL ve ortak yazma](prompt/01-indeks-ttl-ve-ortak-yazma.md)
   - [2. Functions: arkadaşlık, davet, düello](prompt/02-functions-arkadaslik-davet-duello.md)
   - [3. Functions: kuyruk, karar, ceza, yorum, rozet](prompt/03-functions-kuyruk-karar-ceza-yorum-rozet.md)
   - [4. Functions: hesap silme](prompt/04-functions-hesap-silme.md)
   - [5. Domain ve data](prompt/05-domain-ve-data.md)
   - [6. Ekranlar](prompt/06-ekranlar.md)
   - [7. Testler](prompt/07-testler.md)
   - [8. Dokümantasyon](prompt/08-dokumantasyon.md)
   - [9. Kurallar](prompt/09-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-28 | İlk sürüm: modül dokümanıyla birlikte yazıldı. D1–D14 onaylandı, kararlar docs/02–05'e ve ilgili modüllere işlendi |
| 2026-12-29 | Kod ve testler yazıldı; §7 dolduruldu |
| 2026-12-29 | Telefondaki manuel akış tamamlandı |
