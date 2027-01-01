# Prompt 08 — Rozetler, Yorumlar ve Tepkiler

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı |
| Tarih | 2026-12-28 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 03, 06, 07 |
| Referans dokümanlar | `docs/modules/badges-comments.md` (birincil), `docs/modules/checkins-review.md`, `docs/modules/leaderboard-penalties.md`, `docs/02-functional-requirements.md` §7–8, `docs/04-database-design.md` §3.6, §3.11–3.13, §6, `docs/05-ui-ux-guidelines.md` §3–7, `docs/06-authentication-authorization.md` §2–6 |

## 1. Hedef

Düellonun sosyal tarafını ve başarı rozetlerini Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Kanıta yorum yazma, silme, hakemin gizlemesi, bildirme
- Kanıta emoji tepkisi
- Altı başlangıç rozetinin otomatik verilmesi ve profildeki vitrin
- Kanıt veya hesap silinince bunların temizlenmesi

**Kapsam dışı:**
- Yorum ve rozet bildirimleri (Prompt 09)
- Rozet yönetimi, rapor kuyruğu, gizlenen yorumu geri açma, rozet görseli (Prompt 10)
- Yorumu düzenleme, yanıtlama, etiketleme

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. Kurallar ve indeks](prompt/01-kurallar-ve-indeks.md)
   - [2. Functions: tepki ve yorum sayısı](prompt/02-functions-tepki-ve-yorum-sayisi.md)
   - [3. Functions: rozetler](prompt/03-functions-rozetler.md)
   - [4. Functions: hesap silme](prompt/04-functions-hesap-silme.md)
   - [5. Domain ve data](prompt/05-domain-ve-data.md)
   - [6. Ekranlar: yorum ve tepki](prompt/06-ekranlar-yorum-ve-tepki.md)
   - [7. Ekranlar: rozet vitrini](prompt/07-ekranlar-rozet-vitrini.md)
   - [8. Testler](prompt/08-testler.md)
   - [9. Dokümantasyon](prompt/09-dokumantasyon.md)
   - [10. Kurallar](prompt/10-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-28 | İlk sürüm: modül dokümanıyla birlikte yazıldı. D1–D14 onaylandı, kararlar docs/02–06'ya işlendi |
| 2026-12-28 | Kod ve testler yazıldı; §7 dolduruldu. Telefondaki manuel akış bekliyor |
| 2026-12-28 | Telefondaki manuel akış tamamlandı, tepki satırı düzeltildi |
