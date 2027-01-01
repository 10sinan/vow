# Prompt 06 — Check-in ve Hakem İncelemesi

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı |
| Tarih | 2026-12-26 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 03, 05 |
| Referans dokümanlar | `docs/modules/checkins-review.md` (birincil), `docs/modules/challenges.md`, `docs/02-functional-requirements.md` §4–5, `docs/04-database-design.md` §3.6–3.8, §5–6, `docs/05-ui-ux-guidelines.md` §3–7, `docs/06-authentication-authorization.md` §2–5 |

## 1. Hedef

Aktif düelloda kanıttan karara kadar olan akışı Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Fotoğraflı kanıt yükleme, düzenleme, silme
- Hakem kuyruğu; onay, ret, ek kanıt isteme
- Ek kanıt, itiraz ve süresi dolan adımların kendiliğinden sonuçlanması
- Ana Sayfa'da bugünkü kanıt kartları; düelloda akış ve ilerleme takvimi
- Uygunsuz kanıtı bildirme (Prompt 04 D8 buraya bıraktı)
- Hesabı silinen hakemin yerine yenisi; hesap silinince kanıtların temizlenmesi
- Küçük düzeltme: kategori yokken çıkan yanıltıcı "Kategoriler yüklenemedi" mesajı

**Kapsam dışı:**
- `missed`, puan, seri, ceza, düellonun bitişi (Prompt 07)
- Yorum ve tepki (Prompt 08), bildirim ve hatırlatma (Prompt 09)
- Admin'e eskalasyon, yasaklanan hakem, dondurulmuş düelloda süre uzatma (Prompt 10)
- Onay animasyonu (docs/05 §6; seri alevi ile birlikte Prompt 07)
- Konum bilgisi (FR-CI-09), küçük resim

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. Onaylanan kararları dokümanlara işle](prompt/01-onaylanan-kararlari-dokumanlara-isle.md)
   - [2. Security Rules ve testleri](prompt/02-security-rules-ve-testleri.md)
   - [3. Functions: saf mantık](prompt/03-functions-saf-mantik.md)
   - [4. Functions: kanıt ve inceleme callable'ları](prompt/04-functions-kanit-ve-inceleme-callable-lari.md)
   - [5. Functions: yeni hakem](prompt/05-functions-yeni-hakem.md)
   - [6. Betikler](prompt/06-betikler.md)
   - [7. Domain ve data](prompt/07-domain-ve-data.md)
   - [8. Ekranlar](prompt/08-ekranlar.md)
   - [9. Testler](prompt/09-testler.md)
   - [10. Dokümantasyon](prompt/10-dokumantasyon.md)
   - [11. Kurallar](prompt/11-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-26 | İlk sürüm: modül dokümanı ve onay bekleyen kararlarla (D1–D15) birlikte yazıldı; dört bağımsız incelemenin bulguları işlendi |
| 2026-12-26 | D1–D15 onaylandı, kararlar docs/02–06'ya işlendi |
| 2026-12-26 | Uygulandı; iki bağımsız incelemenin bulguları düzeltildi |
| 2026-12-26 | Gerçek telefonda manuel akış yapıldı, karar ekranı düzeltildi |
