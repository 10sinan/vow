# Prompt 05 — Düellolar

| Alan | Değer |
|---|---|
| Durum | ✅ Tamamlandı |
| Tarih | 2026-12-24 |
| Model / Araç | Claude Code |
| Bağımlı olduğu prompt'lar | 03, 04 |
| Referans dokümanlar | `docs/modules/challenges.md` (birincil), `docs/02-functional-requirements.md` §3, `docs/04-database-design.md` §3.3–3.5, §3.16, `docs/05-ui-ux-guidelines.md` §3–7, `docs/06-authentication-authorization.md` §2–3, §5 |

## 1. Hedef

Düelloyu kurulumdan başlangıcına kadar Firebase Emulator üzerinde uçtan uca çalıştırmak:

- Oluşturma sihirbazı, taslak, yayınlama, düzenleme, iptal
- Hakem atama, arkadaş daveti, kodla katılma, önizleme, ayrılma, çıkarma
- Başlangıç anında otomatik başlama veya iptal
- Düellolar sekmesi, (+) butonu, düello özeti, Ana Sayfa'da düello bölümü, ortak düellolar
- `userSnapshot` güncellemesi ve hesap silinince düello kayıtlarının temizlenmesi
- Başlangıç kategorileri

**Kapsam dışı:**
- Check-in, akış, ilerleme takvimi (Prompt 06)
- Düellonun bitişi, puan, liderlik, ceza, "kusursuz düello" (Prompt 07)
- Bildirim gönderimi (Prompt 09), admin ekranları (Prompt 10)
- Şablonlar (FR-CH-12), ceza katlanması (FR-SC-04), deep link

## Bölümler

1. [Bağlam ve kararlar](baglam.md) (§2): başlangıçtaki durum, dikkat edilecekler, alınan kararlar
2. Prompt (§3): tek bir metin olarak yazıldı, okunması kolay olsun diye adımlarına bölündü
   - [0. Görev ve okunacaklar](prompt/00-gorev.md)
   - [1. Kararları dokümanlara işle](prompt/01-kararlari-dokumanlara-isle.md)
   - [2. Security Rules ve testleri](prompt/02-security-rules-ve-testleri.md)
   - [3. Functions: ortak mantık](prompt/03-functions-ortak-mantik.md)
   - [4. Functions: callable, trigger, zamanlayıcı](prompt/04-functions-callable-trigger-zamanlayici.md)
   - [5. Betikler](prompt/05-betikler.md)
   - [6. Domain ve data](prompt/06-domain-ve-data.md)
   - [7. Ekranlar](prompt/07-ekranlar.md)
   - [8. Oturum](prompt/08-oturum.md)
   - [9. Testler](prompt/09-testler.md)
   - [10. Dokümantasyon](prompt/10-dokumantasyon.md)
   - [11. Kurallar](prompt/11-kurallar.md)
3. [Çıktılar, kabul kriterleri ve doğrulama](kabul-kriterleri.md) (§4–6)
4. [Sonuç ve notlar](sonuc.md) (§7): yapılanlar, sapmalar, doğrulama sonuçları

## 8. Revizyon Geçmişi

| Tarih | Değişiklik |
|---|---|
| 2026-12-24 | İlk sürüm: modül dokümanı ve onay bekleyen kararlarla (D1–D14) birlikte yazıldı |
| 2026-12-24 | D1–D14 onaylandı ve uygulandı; iki bağımsız incelemenin bulguları düzeltildi, manuel akış yapıldı |
| 2026-12-24 | CI geçti, prompt kapatıldı |
| 2026-12-26 | Gerçek telefon denemesinin sonuçları eklendi |
